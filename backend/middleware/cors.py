"""
CORS & Security Headers Middleware
Configures Cross-Origin Resource Sharing for iOS and Web Admin clients.
"""

from typing import Dict
from ..config import settings

def apply_cors_headers(headers: Dict[str, str], origin: str = "*") -> Dict[str, str]:
    """Appends standard CORS and security headers to response headers dictionary."""
    allowed_origins = settings.CORS_ALLOWED_ORIGINS
    allow_origin = origin if ("*" in allowed_origins or origin in allowed_origins) else (allowed_origins[0] if allowed_origins else "*")
    
    headers["Access-Control-Allow-Origin"] = allow_origin
    headers["Access-Control-Allow-Methods"] = "GET, POST, PUT, PATCH, DELETE, OPTIONS"
    headers["Access-Control-Allow-Headers"] = "Content-Type, Authorization, X-Profile-ID, X-Device-ID, X-App-Version, Accept"
    headers["Access-Control-Allow-Credentials"] = "true"
    headers["Access-Control-Max-Age"] = "86400"
    
    # Standard Security Headers
    headers["X-Content-Type-Options"] = "nosniff"
    headers["X-Frame-Options"] = "DENY"
    headers["X-XSS-Protection"] = "1; mode=block"
    
    return headers
