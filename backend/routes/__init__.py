from .router import router, Router, Route
from .health import register_health_routes
from .auth import register_auth_routes

# Automatically register routes on global router
register_health_routes(router)
register_auth_routes(router)

__all__ = ["router", "Router", "Route", "register_health_routes", "register_auth_routes"]
