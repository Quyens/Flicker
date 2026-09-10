from .router import router, Router, Route
from .health import register_health_routes
from .auth import register_auth_routes
from .catalog import register_catalog_routes

# Automatically register routes on global router
register_health_routes(router)
register_auth_routes(router)
register_catalog_routes(router)

__all__ = [
    "router", "Router", "Route",
    "register_health_routes", "register_auth_routes", "register_catalog_routes"
]
