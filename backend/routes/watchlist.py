"""
Watchlist API Routes
Registers authenticated routes for Watchlist operations.
All routes require valid JWT authorization (is_public=False).
"""

from .router import Router
from ..controllers.watchlist_controller import watchlist_controller, WatchlistController

def register_watchlist_routes(router: Router, controller: WatchlistController = None):
    ctrl = controller or watchlist_controller

    # 1. Get Watchlist
    router.add_route("GET", "/api/v1/watchlist", ctrl.get_watchlist, is_public=False)

    # 2. Add to Watchlist (supports both POST /watchlist with body and POST /watchlist/{movieId})
    router.add_route("POST", "/api/v1/watchlist", ctrl.add_to_watchlist, is_public=False)
    router.add_route("POST", "/api/v1/watchlist/{movieId}", ctrl.add_to_watchlist, is_public=False)

    # 3. Check whether movie is in Watchlist
    router.add_route("GET", "/api/v1/watchlist/check/{movieId}", ctrl.check_watchlist, is_public=False)
    router.add_route("GET", "/api/v1/watchlist/{movieId}", ctrl.check_watchlist, is_public=False)

    # 4. Remove from Watchlist
    router.add_route("DELETE", "/api/v1/watchlist/{movieId}", ctrl.remove_from_watchlist, is_public=False)
