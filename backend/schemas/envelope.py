"""
Standard JSON Response Envelope for Flicker API
Format complies strictly with docs/backend/API_SPECIFICATION.md
"""

from typing import Any, Dict, Optional

def success_response(data: Any = None, meta: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
    """Generates a standard API success response dictionary."""
    return {
        "success": True,
        "data": data,
        "error": None,
        "meta": meta
    }

def error_response(code: str, message: str, details: Optional[Any] = None) -> Dict[str, Any]:
    """Generates a standard API error response dictionary."""
    return {
        "success": False,
        "data": None,
        "error": {
            "code": code,
            "message": message,
            "details": details or []
        },
        "meta": None
    }
