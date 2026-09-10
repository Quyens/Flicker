"""
Security and Token Verification Foundation for Flicker
Provides base HMAC-SHA256 signature verification and token decoding.
"""

import hmac
import hashlib
import base64
import json
import time
from typing import Any, Dict, Optional, Tuple
from ..config import settings

def base64url_encode(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).decode('utf-8').rstrip('=')

def base64url_decode(data: str) -> bytes:
    padding = '=' * (4 - len(data) % 4)
    return base64.urlsafe_b64decode(data + padding)

def sign_jwt(payload: Dict[str, Any], secret: Optional[str] = None, expires_in_seconds: int = 900) -> str:
    """Creates a signed JWT with standard Header, Payload and HMAC-SHA256 signature."""
    secret = secret or settings.JWT_SECRET
    header = {"alg": "HS256", "typ": "JWT"}
    
    current_time = int(time.time())
    payload = payload.copy()
    payload["iat"] = current_time
    payload["exp"] = current_time + expires_in_seconds
    
    header_encoded = base64url_encode(json.dumps(header, separators=(',', ':')).encode('utf-8'))
    payload_encoded = base64url_encode(json.dumps(payload, separators=(',', ':')).encode('utf-8'))
    
    signature_input = f"{header_encoded}.{payload_encoded}".encode('utf-8')
    signature = hmac.new(secret.encode('utf-8'), signature_input, hashlib.sha256).digest()
    signature_encoded = base64url_encode(signature)
    
    return f"{header_encoded}.{payload_encoded}.{signature_encoded}"

def verify_jwt(token: str, secret: Optional[str] = None) -> Tuple[bool, Optional[Dict[str, Any]], Optional[str]]:
    """
    Verifies JWT signature and expiry.
    Returns: (is_valid: bool, claims: dict or None, error_message: str or None)
    """
    secret = secret or settings.JWT_SECRET
    parts = token.split('.')
    if len(parts) != 3:
        return False, None, "Invalid token format: must contain 3 segments"
    
    header_encoded, payload_encoded, signature_encoded = parts
    signature_input = f"{header_encoded}.{payload_encoded}".encode('utf-8')
    expected_sig = hmac.new(secret.encode('utf-8'), signature_input, hashlib.sha256).digest()
    expected_sig_encoded = base64url_encode(expected_sig)
    
    if not hmac.compare_digest(signature_encoded, expected_sig_encoded):
        return False, None, "Invalid signature"
    
    try:
        payload_bytes = base64url_decode(payload_encoded)
        payload = json.loads(payload_bytes.decode('utf-8'))
    except Exception as e:
        return False, None, f"Failed to decode payload: {str(e)}"
    
    # Expiration check
    current_time = int(time.time())
    if "exp" in payload and payload["exp"] < current_time:
        return False, None, "Token has expired"
        
    return True, payload, None
