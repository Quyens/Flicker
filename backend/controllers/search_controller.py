"""
Search Controller
Handles HTTP requests for unified search, dedicated movie search, and people search
with query validation, rate-limiting guards, and response envelope formatting.
"""

from typing import Any, Dict, Optional, Tuple

from .base import BaseController
from ..services.search_service import SearchService, search_service
from ..schemas.search import validate_search_params
from ..middleware.rate_limit import RateLimiter
from ..utils.errors import RateLimitError

class SearchController(BaseController):
    def __init__(self, service: Optional[SearchService] = None):
        self.service = service or search_service
        # Dedicated search rate limiter: 40 queries/minute per client to block aggressive scrapers
        self.search_limiter = RateLimiter()
        self.search_limit_per_minute = 40

    def _check_rate_limit(self, client_ip: str):
        """Enforces search-specific rate limiting."""
        # Temporarily use dedicated client ID for search
        client_key = f"search:{client_ip}"
        now = self.search_limiter.clients.get(client_key, [])
        # Window of 60 seconds
        import time
        cutoff = time.time() - 60
        active_requests = [t for t in now if t > cutoff]
        if len(active_requests) >= self.search_limit_per_minute:
            self.search_limiter.clients[client_key] = active_requests
            raise RateLimitError("Search rate limit exceeded. Please wait a moment before searching again.")
        active_requests.append(time.time())
        self.search_limiter.clients[client_key] = active_requests

    def search_unified(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/search"""
        client_ip = getattr(request, "client_ip", "127.0.0.1")
        self._check_rate_limit(client_ip)

        validated = validate_search_params(getattr(request, "query_params", {}))
        bypass_cache = getattr(request, "query_params", {}).get("refresh", "").lower() in ("true", "1")

        data, meta = self.service.search_unified(validated, bypass_cache=bypass_cache)
        return 200, self.success(data=data, meta=meta)

    def search_movies(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/search/movies"""
        client_ip = getattr(request, "client_ip", "127.0.0.1")
        self._check_rate_limit(client_ip)

        validated = validate_search_params(getattr(request, "query_params", {}))
        bypass_cache = getattr(request, "query_params", {}).get("refresh", "").lower() in ("true", "1")

        data, meta = self.service.search_movies(validated, bypass_cache=bypass_cache)
        return 200, self.success(data=data, meta=meta)

    def search_people(self, request: Any) -> Tuple[int, Dict[str, Any]]:
        """Handles GET /api/v1/search/people"""
        client_ip = getattr(request, "client_ip", "127.0.0.1")
        self._check_rate_limit(client_ip)

        validated = validate_search_params(getattr(request, "query_params", {}))
        bypass_cache = getattr(request, "query_params", {}).get("refresh", "").lower() in ("true", "1")

        data, meta = self.service.search_people(validated, bypass_cache=bypass_cache)
        return 200, self.success(data=data, meta=meta)

search_controller = SearchController()
