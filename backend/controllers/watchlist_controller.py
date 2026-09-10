"""
Watchlist Controller
Handles HTTP requests for authenticated Watchlist operations:
- GET /api/v1/watchlist
- POST /api/v1/watchlist/{movieId} & POST /api/v1/watchlist
- DELETE /api/v1/watchlist/{movieId}
- GET /api/v1/watchlist/check/{movieId}
"""

from typing import Any, Dict, Optional, Tuple

from .base import BaseController
from ..services.watchlist_service import WatchlistService, watchlist_service
from ..schemas.watchlist import (
    validate_watchlist_query,
    validate_movie_id_param,
    validate_add_watchlist_payload
)

class WatchlistController(BaseController):
    def __init__(self, service: Optional[WatchlistService] = None):
        self.service = service or watchlist_service

    def get_watchlist(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/watchlist"""
        user_id = request.user.get("sub")
        profile_id = getattr(request, "profile_id", None)
        validated_query = validate_watchlist_query(getattr(request, "query_params", {}))

        data, meta = self.service.get_watchlist(user_id, profile_id, validated_query)
        return 200, self.success(data=data, meta=meta)

    def add_to_watchlist(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles POST /api/v1/watchlist/{movieId} and POST /api/v1/watchlist"""
        user_id = request.user.get("sub")
        profile_id = getattr(request, "profile_id", None)

        # Support both path parameter and JSON body payload
        path_movie_id = getattr(request, "path_params", {}).get("movieId")
        if path_movie_id:
            movie_id = validate_movie_id_param(path_movie_id)
        else:
            movie_id = validate_add_watchlist_payload(getattr(request, "body", b""))

        data = self.service.add_to_watchlist(user_id, profile_id, movie_id)
        return 201, self.success(data=data, meta={"message": "Successfully added to Watchlist"})

    def remove_from_watchlist(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles DELETE /api/v1/watchlist/{movieId}"""
        user_id = request.user.get("sub")
        profile_id = getattr(request, "profile_id", None)
        movie_id = validate_movie_id_param(request.path_params.get("movieId"))

        data = self.service.remove_from_watchlist(user_id, profile_id, movie_id)
        return 200, self.success(data=data)

    def check_watchlist(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/watchlist/check/{movieId}"""
        user_id = request.user.get("sub")
        profile_id = getattr(request, "profile_id", None)
        movie_id = validate_movie_id_param(request.path_params.get("movieId"))

        data = self.service.is_in_watchlist(user_id, profile_id, movie_id)
        return 200, self.success(data=data)

watchlist_controller = WatchlistController()
