"""
Home Controller
Handles HTTP requests for Flicker's Home discovery feed and paginated section feeds.
"""

from typing import Any, Dict, Optional, Tuple

from .base import BaseController
from ..services.home_service import HomeService, home_service
from ..schemas.catalog import validate_catalog_query, validate_genre_id_param

class HomeController(BaseController):
    def __init__(self, service: Optional[HomeService] = None):
        self.service = service or home_service

    def get_home_feed(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/home (Consolidated Feed)"""
        raw_refresh = getattr(request, "query_params", {}).get("refresh", "")
        bypass_cache = raw_refresh.lower() in ("true", "1", "yes")

        data, etag, is_hit = self.service.get_home_feed(bypass_cache=bypass_cache)
        meta = {
            "cached": is_hit,
            "etag": etag,
            "cacheTtlSeconds": 60
        }
        return 200, self.success(data=data, meta=meta)

    def get_featured(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/home/featured"""
        data = self.service.get_featured_section()
        return 200, self.success(data=data)

    def get_trending(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/home/trending"""
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.get_trending_section(
            page=validated_query["page"],
            limit=validated_query["limit"]
        )
        return 200, self.success(data=data, meta=meta)

    def get_popular(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/home/popular"""
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.get_popular_section(
            page=validated_query["page"],
            limit=validated_query["limit"]
        )
        return 200, self.success(data=data, meta=meta)

    def get_top_rated(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/home/top-rated"""
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.get_top_rated_section(
            page=validated_query["page"],
            limit=validated_query["limit"]
        )
        return 200, self.success(data=data, meta=meta)

    def get_new_releases(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/home/new-releases"""
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        data, meta = self.service.get_new_releases_section(
            page=validated_query["page"],
            limit=validated_query["limit"]
        )
        return 200, self.success(data=data, meta=meta)

    def get_genre_section(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/home/genres/{id}"""
        genre_id = validate_genre_id_param(request.path_params.get("id"))
        validated_query = validate_catalog_query(getattr(request, "query_params", {}))
        genre_dict, movies, meta = self.service.get_genre_section(
            genre_id=genre_id,
            page=validated_query["page"],
            limit=validated_query["limit"]
        )
        data = {
            "genre": genre_dict,
            "movies": movies
        }
        return 200, self.success(data=data, meta=meta)

home_controller = HomeController()
