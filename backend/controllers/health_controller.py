"""
Health Controller
Handles health verification endpoints for load balancers and monitoring agents.
"""

from typing import Any, Dict, Tuple
from .base import BaseController
from ..services.health_service import health_service

class HealthController(BaseController):
    def check_health(self) -> Tuple[int, Dict[str, Any]]:
        payload = health_service.get_health_status()
        status_code = 200 if payload.get("status") == "healthy" else 200 # Returns 200 with status=degraded to avoid crashing orchestrator
        return status_code, self.success(data=payload)

health_controller = HealthController()
