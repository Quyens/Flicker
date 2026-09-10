"""
Health Service
Aggregates health metrics, uptime, and database reachability.
"""

import time
from typing import Any, Dict
from ..config import settings
from ..database.connection import db_manager
from ..schemas.health import make_health_payload

class HealthService:
    def __init__(self):
        self.start_time = time.time()

    def get_health_status(self) -> Dict[str, Any]:
        uptime = time.time() - self.start_time
        db_status = db_manager.check_health()
        
        return make_health_payload(
            app_name=settings.APP_NAME,
            version=settings.APP_VERSION,
            environment=settings.ENV,
            uptime_seconds=uptime,
            database_status=db_status
        )

health_service = HealthService()
