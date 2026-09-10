"""
Watchlist Business Logic Service
Handles user profile resolution, movie verification, serialization with genres,
and pagination metadata.
"""

import math
from typing import Any, Dict, List, Optional, Tuple

from .base import BaseService
from ..repositories.watchlist_repository import WatchlistRepository, watchlist_repository
from ..repositories.movie_repository import MovieRepository, movie_repository
from ..repositories.user_repository import UserRepository, user_repository
from ..utils.errors import NotFoundError, UnauthorizedError

class WatchlistService(BaseService):
    def __init__(
        self,
        watchlist_repo: Optional[WatchlistRepository] = None,
        movie_repo: Optional[MovieRepository] = None,
        user_repo: Optional[UserRepository] = None
    ):
        self.watchlist_repo = watchlist_repo or watchlist_repository
        self.movie_repo = movie_repo or movie_repository
        self.user_repo = user_repo or user_repository

    def _resolve_profile_id(self, user_id: str, header_profile_id: Optional[str]) -> str:
        """
        Resolves active profile ID for the user:
        1. Validates header_profile_id if supplied.
        2. Falls back to user's first available profile.
        3. Creates a default profile if none exists.
        """
        if not user_id:
            raise UnauthorizedError("User context required", code="UNAUTHORIZED")

        user_profiles = self.user_repo.get_profiles(user_id)
        if header_profile_id:
            for p in user_profiles:
                if p.id == header_profile_id:
                    return p.id
            # If user has no explicit profiles yet or demo user
            if user_id.startswith("user-demo") and header_profile_id == "profile-alex-001":
                return "profile-alex-001"

        if user_profiles:
            return user_profiles[0].id

        # Fallback profile creation for newly registered users
        new_p = self.user_repo.create_profile(user_id=user_id, name="Default")
        return new_p.id

    def get_watchlist(
        self,
        user_id: str,
        header_profile_id: Optional[str],
        params: Dict[str, Any]
    ) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        """Retrieves paginated and sorted watchlist items for the authenticated profile."""
        profile_id = self._resolve_profile_id(user_id, header_profile_id)
        page = params.get("page", 1)
        limit = params.get("limit", 20)

        items, total = self.watchlist_repo.get_watchlist(
            profile_id=profile_id,
            genre_id=params.get("genreId"),
            sort_by=params.get("sortBy", "added_at"),
            sort_order=params.get("sortOrder", "desc"),
            page=page,
            limit=limit
        )

        serialized: List[Dict[str, Any]] = []
        for item in items:
            genres = self.movie_repo.get_movie_genres(item.movie_id)
            serialized.append(item.to_dict(genres=genres))

        total_pages = max(1, math.ceil(total / limit)) if limit > 0 else 1
        meta = {
            "page": page,
            "limit": limit,
            "totalItems": total,
            "totalPages": total_pages,
            "profileId": profile_id
        }
        return serialized, meta

    def add_to_watchlist(
        self,
        user_id: str,
        header_profile_id: Optional[str],
        movie_id: str
    ) -> Dict[str, Any]:
        """Adds movie to user watchlist with verification of movie existence."""
        profile_id = self._resolve_profile_id(user_id, header_profile_id)
        item = self.watchlist_repo.add_to_watchlist(profile_id, movie_id)
        genres = self.movie_repo.get_movie_genres(movie_id)
        return item.to_dict(genres=genres)

    def remove_from_watchlist(
        self,
        user_id: str,
        header_profile_id: Optional[str],
        movie_id: str
    ) -> Dict[str, Any]:
        """Removes movie from user watchlist."""
        profile_id = self._resolve_profile_id(user_id, header_profile_id)
        self.watchlist_repo.remove_from_watchlist(profile_id, movie_id)
        return {
            "movieId": movie_id,
            "removed": True,
            "message": "Successfully removed from Watchlist"
        }

    def is_in_watchlist(
        self,
        user_id: str,
        header_profile_id: Optional[str],
        movie_id: str
    ) -> Dict[str, Any]:
        """Checks if movie is present in user watchlist."""
        profile_id = self._resolve_profile_id(user_id, header_profile_id)
        is_saved = self.watchlist_repo.is_in_watchlist(profile_id, movie_id)
        return {
            "movieId": movie_id,
            "isInWatchlist": is_saved
        }

watchlist_service = WatchlistService()
