"""
Base Controller Pattern
"""

from typing import Any, Dict
from ..schemas.envelope import success_response, error_response

class BaseController:
    def success(self, data: Any = None, meta: Dict[str, Any] = None) -> Dict[str, Any]:
        return success_response(data=data, meta=meta)

    def error(self, code: str, message: str, details: Any = None) -> Dict[str, Any]:
        return error_response(code=code, message=message, details=details)
