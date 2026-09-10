"""
HTTP Request Logging Middleware
Measures request duration and logs structured metadata.
"""

import time
from typing import Dict, Any
from ..utils.logger import logger

class RequestLogger:
    @staticmethod
    def log_request(method: str, path: str, status_code: int, duration_ms: float, client_ip: str, error: str = None):
        extra = {
            "method": method,
            "path": path,
            "statusCode": status_code,
            "durationMs": round(duration_ms, 2),
            "clientIp": client_ip
        }
        if error:
            extra["error"] = error
            logger.warn(f"HTTP {method} {path} - {status_code} ({round(duration_ms, 2)}ms)", **extra)
        else:
            logger.info(f"HTTP {method} {path} - {status_code} ({round(duration_ms, 2)}ms)", **extra)
