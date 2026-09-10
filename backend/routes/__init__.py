from .router import router, Router, Route
from .health import register_health_routes

# Automatically register base health routes
register_health_routes(router)

__all__ = ["router", "Router", "Route", "register_health_routes"]
