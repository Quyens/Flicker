"""
Authentication Request Validation Schemas
Enforces strict input validation before controller/service execution.
"""

import re
from typing import Any, Dict, Optional, Tuple
from ..utils.errors import ValidationError

EMAIL_REGEX = re.compile(r"^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+$")

def validate_register_request(data: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    """Validates registration payload: email, password, name."""
    if not isinstance(data, dict):
        raise ValidationError("Request body must be a valid JSON object")

    errors = []
    
    # 1. Email validation
    email = data.get("email")
    if not email or not isinstance(email, str) or not email.strip():
        errors.append({"field": "email", "message": "Email is required and cannot be blank"})
    elif not EMAIL_REGEX.match(email.strip()):
        errors.append({"field": "email", "message": "Invalid email address format"})
    else:
        email = email.strip().lower()

    # 2. Password validation (min 8 chars)
    password = data.get("password")
    if not password or not isinstance(password, str):
        errors.append({"field": "password", "message": "Password is required"})
    elif len(password) < 8:
        errors.append({"field": "password", "message": "Password must be at least 8 characters long"})

    # 3. Name validation (optional, default to capitalized email prefix)
    name = data.get("name")
    if name is not None:
        if not isinstance(name, str) or len(name.strip()) == 0:
            errors.append({"field": "name", "message": "Name cannot be empty if provided"})
        elif len(name.strip()) > 50:
            errors.append({"field": "name", "message": "Name cannot exceed 50 characters"})
        else:
            name = name.strip()
    else:
        if email and isinstance(email, str):
            name = email.split("@")[0].capitalize()
        else:
            name = "Flicker User"

    if errors:
        raise ValidationError("Registration validation failed", details=errors)

    return {
        "email": email,
        "password": password,
        "name": name
    }

def validate_login_request(data: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    """Validates login payload: email and password."""
    if not isinstance(data, dict):
        raise ValidationError("Request body must be a valid JSON object")

    errors = []
    email = data.get("email")
    password = data.get("password")

    if not email or not isinstance(email, str) or not email.strip():
        errors.append({"field": "email", "message": "Email is required"})
    elif not EMAIL_REGEX.match(email.strip()):
        errors.append({"field": "email", "message": "Invalid email address format"})

    if not password or not isinstance(password, str):
        errors.append({"field": "password", "message": "Password is required"})

    if errors:
        raise ValidationError("Login validation failed", details=errors)

    return {
        "email": email.strip().lower(),
        "password": password
    }

def validate_refresh_request(data: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    """Validates token refresh payload: refreshToken."""
    if not isinstance(data, dict):
        raise ValidationError("Request body must be a valid JSON object")

    refresh_token = data.get("refreshToken") or data.get("refresh_token")
    if not refresh_token or not isinstance(refresh_token, str) or not refresh_token.strip():
        raise ValidationError("Validation failed", details=[{"field": "refreshToken", "message": "Refresh token is required"}])

    return {
        "refreshToken": refresh_token.strip()
    }

def validate_forgot_password_request(data: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    """Validates password reset initiation payload: email."""
    if not isinstance(data, dict):
        raise ValidationError("Request body must be a valid JSON object")

    email = data.get("email")
    if not email or not isinstance(email, str) or not email.strip():
        raise ValidationError("Validation failed", details=[{"field": "email", "message": "Email is required"}])
    if not EMAIL_REGEX.match(email.strip()):
        raise ValidationError("Validation failed", details=[{"field": "email", "message": "Invalid email address format"}])

    return {
        "email": email.strip().lower()
    }

def validate_reset_password_request(data: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    """Validates password reset completion payload: token, newPassword."""
    if not isinstance(data, dict):
        raise ValidationError("Request body must be a valid JSON object")

    errors = []
    token = data.get("token") or data.get("resetToken") or data.get("reset_token")
    new_password = data.get("newPassword") or data.get("new_password") or data.get("password")

    if not token or not isinstance(token, str) or not token.strip():
        errors.append({"field": "token", "message": "Reset token is required"})

    if not new_password or not isinstance(new_password, str):
        errors.append({"field": "newPassword", "message": "New password is required"})
    elif len(new_password) < 8:
        errors.append({"field": "newPassword", "message": "New password must be at least 8 characters long"})

    if errors:
        raise ValidationError("Password reset validation failed", details=errors)

    return {
        "token": token.strip(),
        "newPassword": new_password
    }
