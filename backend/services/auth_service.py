"""
Authentication Service
Encapsulates business logic for registration, authentication, token rotation, session management,
and secure password recovery according to Flicker architecture.
"""

import time
from typing import Any, Dict, List, Optional

from ..repositories.user_repository import UserRepository, user_repository
from ..utils.security import (
    hash_password,
    verify_password,
    sign_jwt,
    generate_random_token,
    revoke_token
)
from ..utils.errors import UnauthorizedError, ConflictError, AppError
from .base import BaseService

class AuthService(BaseService):
    def __init__(self, repo: Optional[UserRepository] = None):
        self.user_repo = repo or user_repository

    def register(self, email: str, password: str, name: str) -> Dict[str, Any]:
        """Registers a new user, hashes password, creates master profile, and issues tokens."""
        # 1. Check duplicate account
        existing_user = self.user_repo.find_by_email(email)
        if existing_user:
            raise ConflictError("Email is already registered", code="EMAIL_ALREADY_IN_USE")

        # 2. Hash password with PBKDF2-HMAC-SHA256 (never store plaintext)
        password_hash = hash_password(password)

        # 3. Create user record
        user = self.user_repo.create_user(
            email=email,
            password_hash=password_hash,
            status="active",
            role="subscriber"
        )

        # 4. Create default profile for the user
        profile = self.user_repo.create_profile(
            user_id=user.id,
            name=name,
            is_kids=False,
            maturity_rating="R"
        )

        # 5. Issue dual-token session
        access_token = sign_jwt(
            {"sub": user.id, "email": user.email, "role": user.role},
            expires_in_seconds=900  # 15 minutes
        )
        refresh_token = generate_random_token(32)
        # 30-day refresh token lifespan
        self.user_repo.store_refresh_token(user.id, refresh_token, time.time() + (30 * 86400))

        return {
            "accessToken": access_token,
            "refreshToken": refresh_token,
            "tokenType": "Bearer",
            "expiresIn": 900,
            "user": user.to_dict(include_sensitive=False),
            "profiles": [profile.to_dict()]
        }

    def login(self, email: str, password: str) -> Dict[str, Any]:
        """Verifies credentials safely and issues fresh access and refresh tokens."""
        user = self.user_repo.find_by_email(email)
        if not user or user.status != "active":
            # Constant error message to prevent user enumeration
            raise UnauthorizedError("Invalid email or password", code="INVALID_CREDENTIALS")

        # Verify password in constant time
        if not verify_password(password, user.password_hash):
            raise UnauthorizedError("Invalid email or password", code="INVALID_CREDENTIALS")

        # Issue dual-token session
        access_token = sign_jwt(
            {"sub": user.id, "email": user.email, "role": user.role},
            expires_in_seconds=900
        )
        refresh_token = generate_random_token(32)
        self.user_repo.store_refresh_token(user.id, refresh_token, time.time() + (30 * 86400))

        profiles = self.user_repo.get_profiles(user.id)

        return {
            "accessToken": access_token,
            "refreshToken": refresh_token,
            "tokenType": "Bearer",
            "expiresIn": 900,
            "user": user.to_dict(include_sensitive=False),
            "profiles": [p.to_dict() for p in profiles]
        }

    def refresh(self, refresh_token_str: str) -> Dict[str, Any]:
        """Rotates refresh token and issues fresh access token."""
        token_meta = self.user_repo.get_refresh_token(refresh_token_str)
        if not token_meta or token_meta["expires_at"] < time.time():
            raise UnauthorizedError("Invalid or expired refresh token", code="TOKEN_INVALID")

        user_id = token_meta["user_id"]
        user = self.user_repo.find_by_id(user_id)
        if not user or user.status != "active":
            raise UnauthorizedError("User account not found or inactive", code="TOKEN_INVALID")

        # Refresh Token Rotation: revoke previous token
        self.user_repo.revoke_refresh_token(refresh_token_str)

        # Issue new token pair
        new_refresh_token = generate_random_token(32)
        self.user_repo.store_refresh_token(user.id, new_refresh_token, time.time() + (30 * 86400))

        new_access_token = sign_jwt(
            {"sub": user.id, "email": user.email, "role": user.role},
            expires_in_seconds=900
        )

        return {
            "accessToken": new_access_token,
            "refreshToken": new_refresh_token,
            "tokenType": "Bearer",
            "expiresIn": 900
        }

    def logout(self, access_token: str, refresh_token_str: Optional[str] = None) -> Dict[str, str]:
        """Revokes access token immediately via blacklist and invalidates refresh token."""
        if access_token:
            revoke_token(access_token)

        if refresh_token_str:
            self.user_repo.revoke_refresh_token(refresh_token_str)

        return {"message": "Logged out successfully"}

    def get_current_user(self, user_id: str) -> Dict[str, Any]:
        """Fetches current user profile and linked streaming profiles."""
        user = self.user_repo.find_by_id(user_id)
        if not user or user.status != "active":
            raise UnauthorizedError("User account not found or inactive", code="TOKEN_INVALID")

        profiles = self.user_repo.get_profiles(user.id)
        return {
            "user": user.to_dict(include_sensitive=False),
            "profiles": [p.to_dict() for p in profiles]
        }

    def forgot_password(self, email: str) -> Dict[str, Any]:
        """Generates an expiring password reset token for registered users."""
        user = self.user_repo.find_by_email(email)
        reset_token = None
        if user and user.status == "active":
            reset_token = generate_random_token(32)
            # Reset token valid for 15 minutes
            self.user_repo.store_reset_token(user.email, reset_token, time.time() + 900)

        response = {
            "message": "If this email is registered, password reset instructions have been sent."
        }
        # Include reset token for API verification & testing
        if reset_token:
            response["resetToken"] = reset_token

        return response

    def reset_password(self, reset_token_str: str, new_password: str) -> Dict[str, str]:
        """Validates reset token and sets new password, invalidating old sessions."""
        token_meta = self.user_repo.get_reset_token(reset_token_str)
        if not token_meta or token_meta["expires_at"] < time.time():
            raise UnauthorizedError("Invalid or expired password reset token", code="INVALID_RESET_TOKEN")

        email = token_meta["email"]
        user = self.user_repo.find_by_email(email)
        if not user:
            raise UnauthorizedError("User account not found", code="TOKEN_INVALID")

        # Update password hash
        new_password_hash = hash_password(new_password)
        self.user_repo.update_password(user.id, new_password_hash)

        # Invalidate reset token (single-use)
        self.user_repo.revoke_reset_token(reset_token_str)

        # Invalidate all active refresh tokens for the user to terminate existing sessions
        self.user_repo.revoke_all_user_refresh_tokens(user.id)

        return {"message": "Password has been successfully reset"}

auth_service = AuthService()
