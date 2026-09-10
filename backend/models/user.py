"""
User, Profile, and Authentication Session Models
"""

import time
import uuid
from typing import Any, Dict, List, Optional

class User:
    def __init__(
        self,
        id: str,
        email: str,
        password_hash: str,
        status: str = "active",
        role: str = "subscriber",
        created_at: Optional[float] = None,
        updated_at: Optional[float] = None
    ):
        self.id = id
        self.email = email.strip().lower()
        self.password_hash = password_hash
        self.status = status
        self.role = role
        self.created_at = created_at or time.time()
        self.updated_at = updated_at or time.time()

    def to_dict(self, include_sensitive: bool = False) -> Dict[str, Any]:
        data = {
            "id": self.id,
            "email": self.email,
            "status": self.status,
            "role": self.role,
            "createdAt": self.created_at
        }
        if include_sensitive:
            data["passwordHash"] = self.password_hash
        return data

class Profile:
    def __init__(
        self,
        id: str,
        user_id: str,
        name: str,
        avatar_url: Optional[str] = None,
        is_kids: bool = False,
        pin_code: Optional[str] = None,
        language_code: str = "vi",
        maturity_rating: str = "R",
        created_at: Optional[float] = None,
        updated_at: Optional[float] = None
    ):
        self.id = id
        self.user_id = user_id
        self.name = name.strip()
        self.avatar_url = avatar_url
        self.is_kids = is_kids
        self.pin_code = pin_code
        self.language_code = language_code
        self.maturity_rating = maturity_rating
        self.created_at = created_at or time.time()
        self.updated_at = updated_at or time.time()

    def to_dict(self) -> Dict[str, Any]:
        return {
            "id": self.id,
            "userId": self.user_id,
            "name": self.name,
            "avatarUrl": self.avatar_url,
            "isKids": self.is_kids,
            "hasPin": bool(self.pin_code),
            "languageCode": self.language_code,
            "maturityRating": self.maturity_rating,
            "createdAt": self.created_at
        }
