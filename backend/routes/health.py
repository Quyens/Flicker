"""
Health Check Route Registration
"""

from typing import Any, Dict, Tuple
from ..controllers.health_controller import health_controller

def register_health_routes(router):
    """Registers health check endpoints at both root and api/v1 paths."""
    
    def handle_health(request) -> Tuple[int, Dict[str, Any]]:
        return health_controller.check_health()

    router.add_route("GET", "/health", handle_health, is_public=True)
    router.add_route("GET", "/api/v1/health", handle_health, is_public=True)
