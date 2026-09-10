"""
Health Check Schemas
"""

from typing import Any, Dict

def make_health_payload(
    app_name: str,
    version: str,
    environment: str,
    uptime_seconds: float,
    database_status: Dict[str, Any]
) -> Dict[str, Any]:
    is_healthy = database_status.get("healthy", False)
    return {
        "status": "healthy" if is_healthy else "degraded",
        "app": {
            "name": app_name,
            "version": version,
            "environment": environment,
            "uptimeSeconds": round(uptime_seconds, 2)
        },
        "database": database_status
    }
