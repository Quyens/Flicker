"""
Authentication Middleware Foundation
Extracts and validates JWT Bearer tokens and injects authenticated user context.
"""

from typing import Any, Dict, Optional, Tuple
from ..utils.security import verify_jwt
from ..utils.errors import UnauthorizedError

def authenticate_request(headers: Dict[str, str], optional: bool = False) -> Tuple[bool, Optional[Dict[str, Any]], Optional[str]]:
    """
    Extracts Bearer token from headers and validates signature.
    Returns: (is_authenticated: bool, user_claims: dict or None, profile_id: str or None)
    """
    auth_header = next((v for k, v in headers.items() if k.lower() == "authorization"), "")
    profile_id = next((v for k, v in headers.items() if k.lower() == "x-profile-id"), None)
    
    if not auth_header:
        if optional:
            return False, None, profile_id
        raise UnauthorizedError("Missing Authorization header", code="MISSING_AUTH_HEADER")
        
    parts = auth_header.split()
    if len(parts) != 2 or parts[0].lower() != "bearer":
        if optional:
            return False, None, profile_id
        raise UnauthorizedError("Authorization header must follow 'Bearer <token>' format", code="INVALID_AUTH_FORMAT")
        
    token = parts[1]
    is_valid, claims, error_msg = verify_jwt(token)
    
    if not is_valid:
        if optional:
            return False, None, profile_id
        code = "TOKEN_EXPIRED" if error_msg == "Token has expired" else "TOKEN_INVALID"
        raise UnauthorizedError(error_msg or "Invalid access token", code=code)
        
    claims["_raw_token"] = token
    return True, claims, profile_id
