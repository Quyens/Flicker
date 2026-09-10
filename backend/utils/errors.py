"""
Centralized Error Definitions for Flicker Backend
"""

from typing import Any, Dict, Optional

class AppError(Exception):
    def __init__(
        self,
        message: str,
        code: str = "INTERNAL_ERROR",
        status_code: int = 500,
        details: Optional[Any] = None
    ):
        super().__init__(message)
        self.message = message
        self.code = code
        self.status_code = status_code
        self.details = details or []

    def to_dict(self) -> Dict[str, Any]:
        return {
            "code": self.code,
            "message": self.message,
            "details": self.details
        }

class BadRequestError(AppError):
    def __init__(self, message: str = "Bad Request", details: Optional[Any] = None):
        super().__init__(message, code="BAD_REQUEST", status_code=400, details=details)

class ValidationError(AppError):
    def __init__(self, message: str = "Validation Failed", details: Optional[Any] = None):
        super().__init__(message, code="VALIDATION_ERROR", status_code=422, details=details)

class UnauthorizedError(AppError):
    def __init__(self, message: str = "Unauthorized Access", code: str = "UNAUTHORIZED"):
        super().__init__(message, code=code, status_code=401)

class ForbiddenError(AppError):
    def __init__(self, message: str = "Forbidden Resource", code: str = "FORBIDDEN"):
        super().__init__(message, code=code, status_code=403)

class ConflictError(AppError):
    def __init__(self, message: str = "Resource Conflict", code: str = "CONFLICT", details: Optional[Any] = None):
        super().__init__(message, code=code, status_code=409, details=details)

class NotFoundError(AppError):
    def __init__(self, message: str = "Resource Not Found", code: str = "NOT_FOUND"):
        super().__init__(message, code=code, status_code=404)

class RateLimitError(AppError):
    def __init__(self, message: str = "Too Many Requests. Please slow down."):
        super().__init__(message, code="RATE_LIMIT_EXCEEDED", status_code=429)
