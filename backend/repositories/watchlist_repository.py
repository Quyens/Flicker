"""
Thread-safe Watchlist Repository for Flicker Backend
Manages profile-specific saved movies with duplicate prevention, indexing, sorting, and pagination.
"""

import threading
import time
import uuid
from typing import Any, Dict, List, Optional, Tuple

from ..models.watchlist import WatchlistItem
from ..repositories.movie_repository import movie_repository, MovieRepository
from ..utils.errors import NotFoundError, ConflictError
from .base import BaseRepository

class WatchlistRepository(BaseRepository):
    def __init__(self, movie_repo: Optional[MovieRepository] = None):
        self._lock = threading.Lock()
        self._movie_repo = movie_repo or movie_repository
        
        # Primary storage: (profile_id, movie_id) -> WatchlistItem
        self._watchlist: Dict[Tuple[str, str], WatchlistItem] = {}
        self._seed_data()

    def _seed_data(self):
        """Pre-seeds demo watchlist entries for profile-alex-001 (MockData compatibility)."""
        demo_profile = "profile-alex-001"
        now = time.time()
        seed_items = [
            ("m_dune2", now - 3600),
            ("m_oppenheimer", now - 7200)
        ]
        for mid, ts in seed_items:
            movie = self._movie_repo.find_movie_by_id(mid)
            if movie:
                item = WatchlistItem(
                    id=f"wl_{uuid.uuid4().hex[:12]}",
                    profile_id=demo_profile,
                    movie_id=mid,
                    added_at=ts,
                    movie=movie
                )
                self._watchlist[(demo_profile, mid)] = item

    def reset_for_tests(self):
        """Restores repository data to clean seed state for reproducible testing."""
        with self._lock:
            self._watchlist.clear()
            self._seed_data()

    def get_watchlist(
        self,
        profile_id: str,
        genre_id: Optional[int] = None,
        sort_by: str = "added_at",
        sort_order: str = "desc",
        page: int = 1,
        limit: int = 20
    ) -> Tuple[List[WatchlistItem], int]:
        """
        Retrieves paginated, filtered, and sorted watchlist items for a specific profile.
        """
        with self._lock:
            # 1. Filter by profile_id
            items = [
                item for (pid, _), item in self._watchlist.items()
                if pid == profile_id
            ]

            # Ensure movie object reference is current
            for item in items:
                if not item.movie:
                    item.movie = self._movie_repo.find_movie_by_id(item.movie_id)

            # 2. Filter by genre_id if specified
            if genre_id is not None:
                filtered = []
                for item in items:
                    genres = self._movie_repo.get_movie_genres(item.movie_id)
                    genre_ids = {g.id for g in genres}
                    if genre_id in genre_ids:
                        filtered.append(item)
                items = filtered

            # 3. Sorting
            reverse = (sort_order.lower() != "asc")
            if sort_by == "rating":
                items.sort(
                    key=lambda x: (x.movie.rating if x.movie else 0.0, x.added_at),
                    reverse=reverse
                )
            elif sort_by == "title":
                items.sort(
                    key=lambda x: (x.movie.title.lower() if x.movie else "", x.added_at),
                    reverse=reverse
                )
            elif sort_by in ("release_year", "release_date"):
                items.sort(
                    key=lambda x: (x.movie.release_year if x.movie else "", x.added_at),
                    reverse=reverse
                )
            else:  # "added_at" (default)
                items.sort(key=lambda x: x.added_at, reverse=reverse)

            total_items = len(items)

            # 4. Pagination
            offset = (page - 1) * limit
            paginated = items[offset : offset + limit]

            return paginated, total_items

    def add_to_watchlist(self, profile_id: str, movie_id: str) -> WatchlistItem:
        """
        Adds a movie to profile watchlist with duplicate prevention.
        Raises NotFoundError if movie does not exist.
        Raises ConflictError if movie is already in watchlist.
        """
        with self._lock:
            movie = self._movie_repo.find_movie_by_id(movie_id)
            if not movie:
                raise NotFoundError(f"Movie with ID '{movie_id}' not found", code="MOVIE_NOT_FOUND")

            key = (profile_id, movie_id)
            if key in self._watchlist:
                raise ConflictError(
                    f"Movie with ID '{movie_id}' is already in watchlist",
                    code="ALREADY_IN_WATCHLIST"
                )

            item = WatchlistItem(
                id=f"wl_{uuid.uuid4().hex[:12]}",
                profile_id=profile_id,
                movie_id=movie_id,
                added_at=time.time(),
                movie=movie
            )
            self._watchlist[key] = item
            return item

    def remove_from_watchlist(self, profile_id: str, movie_id: str) -> bool:
        """
        Removes a movie from profile watchlist.
        Raises NotFoundError if item is not found.
        """
        with self._lock:
            key = (profile_id, movie_id)
            if key not in self._watchlist:
                raise NotFoundError(
                    f"Movie with ID '{movie_id}' not found in watchlist",
                    code="WATCHLIST_ITEM_NOT_FOUND"
                )
            del self._watchlist[key]
            return True

    def is_in_watchlist(self, profile_id: str, movie_id: str) -> bool:
        """Checks if a movie is present in the specified profile watchlist."""
        with self._lock:
            return (profile_id, movie_id) in self._watchlist

watchlist_repository = WatchlistRepository()
