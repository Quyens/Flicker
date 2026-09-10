"""
Thread-safe User, Profile, and Authentication Session Repository for Flicker Backend
Supports in-memory persistence with pre-seeded demo user and profiles.
Zero plaintext passwords stored (all passwords use PBKDF2-HMAC-SHA256).
"""

import time
import uuid
import threading
from typing import Any, Dict, List, Optional

from ..models.user import User, Profile
from ..utils.security import hash_password
from .base import BaseRepository

class UserRepository(BaseRepository):
    def __init__(self):
        self._lock = threading.Lock()
        self._users: Dict[str, User] = {}  # user_id -> User
        self._users_by_email: Dict[str, str] = {}  # email -> user_id
        self._profiles: Dict[str, List[Profile]] = {}  # user_id -> List[Profile]
        self._refresh_tokens: Dict[str, Dict[str, Any]] = {}  # token -> {user_id, expires_at}
        self._reset_tokens: Dict[str, Dict[str, Any]] = {}  # token -> {email, expires_at}
        
        self._seed_demo_data()

    def _seed_demo_data(self):
        """Pre-seeds the standard demo user: alex.flicker@cinematic.io / Password123!"""
        demo_user_id = "user-demo-alex-001"
        demo_email = "alex.flicker@cinematic.io"
        # Standard PBKDF2-HMAC-SHA256 password hash for Password123!
        demo_password_hash = hash_password("Password123!")

        demo_user = User(
            id=demo_user_id,
            email=demo_email,
            password_hash=demo_password_hash,
            status="active",
            role="subscriber"
        )
        self._users[demo_user_id] = demo_user
        self._users_by_email[demo_email] = demo_user_id

        # Seed default profiles
        p1 = Profile(
            id="profile-alex-001",
            user_id=demo_user_id,
            name="Alex Rivera",
            avatar_url="https://images.unsplash.com/photo-1534528741775-53994a69daeb",
            is_kids=False,
            maturity_rating="R"
        )
        p2 = Profile(
            id="profile-leo-002",
            user_id=demo_user_id,
            name="Leo (Kids)",
            avatar_url="https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d",
            is_kids=True,
            maturity_rating="PG"
        )
        self._profiles[demo_user_id] = [p1, p2]

    def reset_for_tests(self):
        """Clears all dynamic data and restores pre-seeded demo state."""
        with self._lock:
            self._users.clear()
            self._users_by_email.clear()
            self._profiles.clear()
            self._refresh_tokens.clear()
            self._reset_tokens.clear()
            self._seed_demo_data()

    # --- User Operations ---

    def find_by_email(self, email: str) -> Optional[User]:
        normalized = email.strip().lower()
        with self._lock:
            user_id = self._users_by_email.get(normalized)
            if user_id:
                return self._users.get(user_id)
            return None

    def find_by_id(self, user_id: str) -> Optional[User]:
        with self._lock:
            return self._users.get(user_id)

    def create_user(
        self,
        email: str,
        password_hash: str,
        status: str = "active",
        role: str = "subscriber"
    ) -> User:
        user_id = f"user-{uuid.uuid4()}"
        normalized_email = email.strip().lower()
        user = User(
            id=user_id,
            email=normalized_email,
            password_hash=password_hash,
            status=status,
            role=role
        )
        with self._lock:
            self._users[user_id] = user
            self._users_by_email[normalized_email] = user_id
            self._profiles[user_id] = []
        return user

    def update_password(self, user_id: str, new_password_hash: str) -> bool:
        with self._lock:
            user = self._users.get(user_id)
            if not user:
                return False
            user.password_hash = new_password_hash
            user.updated_at = time.time()
            return True

    # --- Profile Operations ---

    def get_profiles(self, user_id: str) -> List[Profile]:
        with self._lock:
            return list(self._profiles.get(user_id, []))

    def create_profile(
        self,
        user_id: str,
        name: str,
        avatar_url: Optional[str] = None,
        is_kids: bool = False,
        maturity_rating: str = "R"
    ) -> Profile:
        profile_id = f"profile-{uuid.uuid4()}"
        profile = Profile(
            id=profile_id,
            user_id=user_id,
            name=name,
            avatar_url=avatar_url,
            is_kids=is_kids,
            maturity_rating=maturity_rating
        )
        with self._lock:
            if user_id not in self._profiles:
                self._profiles[user_id] = []
            self._profiles[user_id].append(profile)
        return profile

    # --- Refresh Token Operations ---

    def store_refresh_token(self, user_id: str, token: str, expires_at: float):
        with self._lock:
            self._refresh_tokens[token] = {
                "user_id": user_id,
                "expires_at": expires_at,
                "created_at": time.time()
            }

    def get_refresh_token(self, token: str) -> Optional[Dict[str, Any]]:
        with self._lock:
            return self._refresh_tokens.get(token)

    def revoke_refresh_token(self, token: str) -> bool:
        with self._lock:
            return self._refresh_tokens.pop(token, None) is not None

    def revoke_all_user_refresh_tokens(self, user_id: str) -> int:
        """Revokes all refresh tokens belonging to a user (used during password reset)."""
        revoked_count = 0
        with self._lock:
            tokens_to_remove = [
                tok for tok, meta in self._refresh_tokens.items()
                if meta.get("user_id") == user_id
            ]
            for tok in tokens_to_remove:
                del self._refresh_tokens[tok]
                revoked_count += 1
        return revoked_count

    # --- Password Reset Token Operations ---

    def store_reset_token(self, email: str, token: str, expires_at: float):
        normalized = email.strip().lower()
        with self._lock:
            self._reset_tokens[token] = {
                "email": normalized,
                "expires_at": expires_at,
                "created_at": time.time()
            }

    def get_reset_token(self, token: str) -> Optional[Dict[str, Any]]:
        with self._lock:
            return self._reset_tokens.get(token)

    def revoke_reset_token(self, token: str) -> bool:
        with self._lock:
            return self._reset_tokens.pop(token, None) is not None

user_repository = UserRepository()
