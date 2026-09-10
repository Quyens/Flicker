"""
Authentication Routes Registration
Registers public and protected authentication endpoints on the central Router.
"""

from typing import Any
from ..controllers.auth_controller import auth_controller

def register_auth_routes(router: Any):
    """Registers authentication endpoints under /api/v1/auth."""
    
    # 1. Register (Public)
    router.add_route(
        "POST",
        "/api/v1/auth/register",
        auth_controller.register,
        is_public=True
    )

    # 2. Login (Public)
    router.add_route(
        "POST",
        "/api/v1/auth/login",
        auth_controller.login,
        is_public=True
    )

    # 3. Logout (Protected - requires valid Bearer token)
    router.add_route(
        "POST",
        "/api/v1/auth/logout",
        auth_controller.logout,
        is_public=False
    )

    # 4. Refresh Token (Public - exchanges refresh token for new access/refresh tokens)
    router.add_route(
        "POST",
        "/api/v1/auth/refresh",
        auth_controller.refresh,
        is_public=True
    )

    # 5. Get Current User (Protected - requires valid Bearer token)
    router.add_route(
        "GET",
        "/api/v1/auth/me",
        auth_controller.me,
        is_public=False
    )

    # 6. Forgot Password (Public - request password reset link/token)
    router.add_route(
        "POST",
        "/api/v1/auth/forgot-password",
        auth_controller.forgot_password,
        is_public=True
    )

    # 7. Reset Password (Public - reset password with token)
    router.add_route(
        "POST",
        "/api/v1/auth/reset-password",
        auth_controller.reset_password,
        is_public=True
    )
