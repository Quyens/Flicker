"""
Structured Logging Utility for Flicker Backend
Outputs formatted logs with timestamps, latency tracking, and request correlation.
"""

import json
import logging
import time
from datetime import datetime, timezone
from typing import Any, Dict, Optional

class StructuredLogger:
    def __init__(self, name: str = "flicker.backend"):
        self.logger = logging.getLogger(name)
        if not self.logger.handlers:
            handler = logging.StreamHandler()
            formatter = logging.Formatter("%(message)s")
            handler.setFormatter(formatter)
            self.logger.addHandler(handler)
            self.logger.setLevel(logging.INFO)

    def _format(self, level: str, message: str, extra: Optional[Dict[str, Any]] = None) -> str:
        log_entry = {
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "level": level.upper(),
            "message": message
        }
        if extra:
            log_entry.update(extra)
        return json.dumps(log_entry, ensure_ascii=False)

    def info(self, message: str, **kwargs):
        self.logger.info(self._format("info", message, kwargs))

    def warn(self, message: str, **kwargs):
        self.logger.warning(self._format("warn", message, kwargs))

    def error(self, message: str, **kwargs):
        self.logger.error(self._format("error", message, kwargs))

    def debug(self, message: str, **kwargs):
        self.logger.debug(self._format("debug", message, kwargs))

logger = StructuredLogger()
