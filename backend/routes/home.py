"""
Home Screen Route Registration
Registers public API endpoints for the Home screen feed and section discovery.
"""

from typing import Any
from ..controllers.home_controller import home_controller

def register_home_routes(router: Any):
    """Registers Home discovery endpoints on the central Router."""

    # 1. Consolidated Home Feed (Primary entry point for iOS Home screen)
    router.add_route("GET", "/api/v1/home", home_controller.get_home_feed, is_public=True)

    # 2. Section Feeds (For infinite scrolling / See All navigation)
    router.add_route("GET", "/api/v1/home/featured", home_controller.get_featured, is_public=True)
    router.add_route("GET", "/api/v1/home/trending", home_controller.get_trending, is_public=True)
    router.add_route("GET", "/api/v1/home/popular", home_controller.get_popular, is_public=True)
    router.add_route("GET", "/api/v1/home/top-rated", home_controller.get_top_rated, is_public=True)
    router.add_route("GET", "/api/v1/home/new-releases", home_controller.get_new_releases, is_public=True)
    router.add_route("GET", "/api/v1/home/genres/{id}", home_controller.get_genre_section, is_public=True)
