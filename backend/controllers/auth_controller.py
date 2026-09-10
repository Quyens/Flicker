"""
Authentication Controller
Handles HTTP requests for registration, login, token refresh, session revocation, and password recovery.
"""

from typing import Any, Dict, Optional, Tuple

from .base import BaseController
from ..services.auth_service import AuthService, auth_service
from ..schemas.auth import (
    validate_register_request,
    validate_login_request,
    validate_refresh_request,
    validate_forgot_password_request,
    validate_reset_password_request
)
from ..utils.errors import UnauthorizedError

class AuthController(BaseController):
    def __init__(self, service: Optional[AuthService] = None):
        self.service = service or auth_service

    def register(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles POST /api/v1/auth/register"""
        validated = validate_register_request(request.body)
        result = self.service.register(
            email=validated["email"],
            password=validated["password"],
            name=validated["name"]
        )
        return 201, self.success(data=result)

    def login(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles POST /api/v1/auth/login"""
        validated = validate_login_request(request.body)
        result = self.service.login(
            email=validated["email"],
            password=validated["password"]
        )
        return 200, self.success(data=result)

    def logout(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles POST /api/v1/auth/logout (Protected)"""
        # Extract token from authenticated request context
        token = None
        if hasattr(request, "user") and isinstance(request.user, dict):
            token = request.user.get("_raw_token")

        if not token:
            auth_header = getattr(request, "headers", {}).get("Authorization") or ""
            parts = auth_header.split()
            if len(parts) == 2 and parts[0].lower() == "bearer":
                token = parts[1]

        refresh_token = None
        if hasattr(request, "body") and isinstance(request.body, dict):
            refresh_token = request.body.get("refreshToken") or request.body.get("refresh_token")

        result = self.service.logout(token, refresh_token)
        return 200, self.success(data=result)

    def refresh(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles POST /api/v1/auth/refresh"""
        validated = validate_refresh_request(request.body)
        result = self.service.refresh(validated["refreshToken"])
        return 200, self.success(data=result)

    def me(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/auth/me (Protected)"""
        if not hasattr(request, "user") or not request.user:
            raise UnauthorizedError("Missing authenticated user context", code="MISSING_AUTH_HEADER")

        user_id = request.user.get("sub") or request.user.get("userId")
        if not user_id:
            raise UnauthorizedError("Invalid user identity in token claims", code="TOKEN_INVALID")

        result = self.service.get_current_user(user_id)
        return 200, self.success(data=result)

    def forgot_password(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles POST /api/v1/auth/forgot-password"""
        validated = validate_forgot_password_request(request.body)
        result = self.service.forgot_password(validated["email"])
        return 200, self.success(data=result)

    def reset_password(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles POST /api/v1/auth/reset-password"""
        validated = validate_reset_password_request(request.body)
        result = self.service.reset_password(
            reset_token_str=validated["token"],
            new_password=validated["newPassword"]
        )
        return 200, self.success(data=result)

auth_controller = AuthController()
