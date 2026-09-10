"""
Catalog Controller
Handles HTTP requests for Movies, Genres, People, Cast, Directors, Seasons, and Episodes.
"""

from typing import Any, Dict, Optional, Tuple

from .base import BaseController
from ..services.catalog_service import CatalogService, catalog_service
from ..schemas.catalog import (
    validate_catalog_query,
    validate_id_param,
    validate_genre_id_param
)

class CatalogController(BaseController):
    def __init__(self, service: Optional[CatalogService] = None):
        self.service = service or catalog_service

    # --- Movies ---

    def list_movies(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies"""
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.list_movies(validated_query)
        return 200, self.success(data=data, meta=meta)

    def get_movie(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies/{id}"""
        movie_id = validate_id_param(request.path_params.get("id"), "id")
        query_params = getattr(request, "query_params", {})
        bypass_cache = query_params.get("refresh", "").lower() in ("true", "1")
        data, etag, is_hit = self.service.get_movie_detail(movie_id, bypass_cache=bypass_cache)
        return 200, self.success(
            data=data,
            meta={
                "cached": is_hit,
                "etag": etag,
                "cacheTtlSeconds": 300
            }
        )


    def get_trending(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies/trending"""
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.get_trending_movies(validated_query)
        return 200, self.success(data=data, meta=meta)

    def get_featured(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies/featured"""
        data = self.service.get_featured_movie()
        return 200, self.success(data=data)

    def get_top_rated(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies/top-rated"""
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.get_top_rated_movies(validated_query)
        return 200, self.success(data=data, meta=meta)

    def get_new_releases(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies/new-releases"""
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.get_new_releases(validated_query)
        return 200, self.success(data=data, meta=meta)

    def get_coming_soon(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies/coming-soon"""
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.get_coming_soon(validated_query)
        return 200, self.success(data=data, meta=meta)

    def get_similar(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies/{id}/similar"""
        movie_id = validate_id_param(request.path_params.get("id"), "id")
        limit = 6
        raw_limit = getattr(request, "query_params", {}).get("limit")
        if raw_limit:
            try:
                limit = max(1, min(20, int(raw_limit)))
            except (ValueError, TypeError):
                pass
        data = self.service.get_similar_movies(movie_id, limit=limit)
        return 200, self.success(data=data)

    def get_movie_cast(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies/{id}/cast"""
        movie_id = validate_id_param(request.path_params.get("id"), "id")
        data = self.service.get_movie_cast(movie_id)
        return 200, self.success(data=data)

    def get_movie_directors(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies/{id}/directors"""
        movie_id = validate_id_param(request.path_params.get("id"), "id")
        data = self.service.get_movie_directors(movie_id)
        return 200, self.success(data=data)

    def get_movie_seasons(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/movies/{id}/seasons"""
        movie_id = validate_id_param(request.path_params.get("id"), "id")
        data = self.service.get_movie_seasons(movie_id)
        return 200, self.success(data=data)

    # --- Genres ---

    def list_genres(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/genres"""
        data = self.service.list_genres()
        return 200, self.success(data=data)

    def get_genre(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/genres/{id}"""
        genre_id = validate_genre_id_param(request.path_params.get("id"))
        data = self.service.get_genre_detail(genre_id)
        return 200, self.success(data=data)

    def get_genre_movies(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/genres/{id}/movies"""
        genre_id = validate_genre_id_param(request.path_params.get("id"))
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.get_movies_by_genre(genre_id, validated_query)
        return 200, self.success(data=data, meta=meta)

    # --- People ---

    def list_people(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/people"""
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.list_people(validated_query)
        return 200, self.success(data=data, meta=meta)

    def get_person(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/people/{id}"""
        person_id = validate_id_param(request.path_params.get("id"), "id")
        data = self.service.get_person_detail(person_id)
        return 200, self.success(data=data)

    def get_person_movies(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/people/{id}/movies"""
        person_id = validate_id_param(request.path_params.get("id"), "id")
        data = self.service.get_person_movies(person_id)
        return 200, self.success(data=data)

    # --- Seasons & Episodes ---

    def get_season(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/seasons/{id}"""
        season_id = validate_id_param(request.path_params.get("id"), "id")
        data = self.service.get_season_detail(season_id)
        return 200, self.success(data=data)

    def get_season_episodes(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/seasons/{id}/episodes"""
        season_id = validate_id_param(request.path_params.get("id"), "id")
        data = self.service.get_season_episodes(season_id)
        return 200, self.success(data=data)

    def get_episode(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/episodes/{id}"""
        episode_id = validate_id_param(request.path_params.get("id"), "id")
        data = self.service.get_episode_detail(episode_id)
        return 200, self.success(data=data)

catalog_controller = CatalogController()
