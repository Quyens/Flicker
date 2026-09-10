"""
Watchlist Domain Model
Represents a movie saved to a user profile's Watchlist with chronological metadata.
"""

import time
from typing import Any, Dict, List, Optional
from .catalog import Movie, Genre

class WatchlistItem:
    def __init__(
        self,
        id: str,
        profile_id: str,
        movie_id: str,
        added_at: Optional[float] = None,
        movie: Optional[Movie] = None
    ):
        self.id = id
        self.profile_id = profile_id
        self.movie_id = movie_id
        self.added_at = added_at if added_at is not None else time.time()
        self.movie = movie

    def to_dict(self, genres: Optional[List[Genre]] = None) -> Dict[str, Any]:
        return {
            "id": self.id,
            "profileId": self.profile_id,
            "movieId": self.movie_id,
            "addedAt": self.added_at,
            "movie": self.movie.to_dict(genres=genres) if self.movie else None
        }
