from .router import router, Router, Route
from .health import register_health_routes
from .auth import register_auth_routes
from .catalog import register_catalog_routes
from .home import register_home_routes
from .search import register_search_routes
from .watchlist import register_watchlist_routes

# Automatically register all core routes on global router
register_health_routes(router)
register_auth_routes(router)
register_catalog_routes(router)
register_home_routes(router)
register_search_routes(router)
register_watchlist_routes(router)

__all__ = [
    "router", "Router", "Route",
    "register_health_routes", "register_auth_routes",
    "register_catalog_routes", "register_home_routes",
    "register_search_routes", "register_watchlist_routes"
]

