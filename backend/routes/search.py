"""
Search Routes Registration
Registers public API endpoints for unified search, dedicated movie search, and people search.
"""

from typing import Any
from ..controllers.search_controller import search_controller

def register_search_routes(router: Any):
    """Registers search endpoints on the central Router."""

    # 1. Dedicated Search Sub-resources (Registered first before general path)
    router.add_route("GET", "/api/v1/search/movies", search_controller.search_movies, is_public=True)
    router.add_route("GET", "/api/v1/search/people", search_controller.search_people, is_public=True)

    # 2. Unified Search (Movies & People)
    router.add_route("GET", "/api/v1/search", search_controller.search_unified, is_public=True)
