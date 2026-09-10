#!/usr/bin/env python3
"""
Authentication & Authorization Test Suite for Flicker Backend
Verifies all requirements from AGENTS.md & User prompt:
1. Successful registration
2. Duplicate account handling (409 Conflict)
3. Successful login
4. Invalid login (401 Invalid credentials)
5. Expired session (401 Token expired)
6. Token refresh & rotation
7. Logout & token revocation blacklist
8. Unauthorized access protection on private endpoints
9. Password reset flow (forgot-password, reset-password, old session invalidation)
10. Input validation (422 Validation error)
11. Live HTTP Server end-to-end authentication flow
"""

import json
import os
import sys
import time
import urllib.request
import urllib.error
import threading
import unittest
from typing import Any, Dict, Optional

# Ensure workspace root is in python path
WORKSPACE_ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
if WORKSPACE_ROOT not in sys.path:
    sys.path.insert(0, WORKSPACE_ROOT)

from backend.routes import router
from backend.repositories.user_repository import user_repository
from backend.utils.security import sign_jwt, verify_jwt, is_token_revoked
from backend.app import RequestContext, create_server
from backend.config import settings

class DummyRequest:
    def __init__(
        self,
        method: str,
        path: str,
        body: Optional[Dict[str, Any]] = None,
        headers: Optional[Dict[str, str]] = None
    ):
        self.method = method
        self.path = path
        self.body = body
        self.headers = headers or {}
        self.query_params = {}
        self.path_params = {}
        self.user = None
        self.profile_id = None
        self.client_ip = "127.0.0.1"

class TestAuthenticationSuite(unittest.TestCase):
    def setUp(self):
        user_repository.reset_for_tests()

    def test_01_successful_registration(self):
        """Verifies creating a new account returns tokens and master profile without exposing password."""
        req = DummyRequest(
            method="POST",
            path="/api/v1/auth/register",
            body={
                "email": "sarah.connor@cinematic.io",
                "password": "SecurePassword2026!",
                "name": "Sarah Connor"
            }
        )
        status, payload, is_pub = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 201)
        self.assertTrue(payload.get("success"))
        data = payload.get("data", {})
        
        # Verify Token bundle
        self.assertIn("accessToken", data)
        self.assertIn("refreshToken", data)
        self.assertEqual(data.get("tokenType"), "Bearer")
        self.assertEqual(data.get("expiresIn"), 900)

        # Verify User info (never expose password hash or plaintext password)
        user = data.get("user", {})
        self.assertEqual(user.get("email"), "sarah.connor@cinematic.io")
        self.assertEqual(user.get("role"), "subscriber")
        self.assertEqual(user.get("status"), "active")
        self.assertNotIn("password", user)
        self.assertNotIn("passwordHash", user)

        # Verify default profile creation
        profiles = data.get("profiles", [])
        self.assertEqual(len(profiles), 1)
        self.assertEqual(profiles[0].get("name"), "Sarah Connor")
        print("  ✓ Successful registration verified.")

    def test_02_duplicate_account(self):
        """Verifies registering with an existing email returns 409 EMAIL_ALREADY_IN_USE."""
        payload = {
            "email": "duplicate.test@cinematic.io",
            "password": "Password123!",
            "name": "Test User"
        }
        # First registration
        req1 = DummyRequest(method="POST", path="/api/v1/auth/register", body=payload)
        status1, _, _ = router.dispatch(req1.method, req1.path, req1)
        self.assertEqual(status1, 201)

        # Second registration with identical email (case-insensitive)
        payload2 = {
            "email": "DUPLICATE.TEST@cinematic.io",
            "password": "Password123!",
            "name": "Another User"
        }
        req2 = DummyRequest(method="POST", path="/api/v1/auth/register", body=payload2)
        status2, res2, _ = router.dispatch(req2.method, req2.path, req2)

        self.assertEqual(status2, 409)
        self.assertFalse(res2.get("success"))
        self.assertEqual(res2.get("error", {}).get("code"), "EMAIL_ALREADY_IN_USE")
        print("  ✓ Duplicate account rejection (409 Conflict) verified.")

    def test_03_successful_login(self):
        """Verifies logging in with valid credentials yields access & refresh tokens."""
        req = DummyRequest(
            method="POST",
            path="/api/v1/auth/login",
            body={
                "email": "alex.flicker@cinematic.io",
                "password": "Password123!"
            }
        )
        status, payload, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        self.assertTrue(payload.get("success"))
        data = payload.get("data", {})
        self.assertIn("accessToken", data)
        self.assertIn("refreshToken", data)
        self.assertEqual(data["user"]["email"], "alex.flicker@cinematic.io")
        self.assertNotIn("passwordHash", data["user"])
        # Demo user has 2 pre-seeded profiles: Alex and Leo (Kids)
        self.assertEqual(len(data.get("profiles", [])), 2)
        print("  ✓ Successful login verified.")

    def test_04_invalid_login(self):
        """Verifies invalid email or password returns 401 INVALID_CREDENTIALS safely."""
        # 1. Wrong password
        req1 = DummyRequest(
            method="POST",
            path="/api/v1/auth/login",
            body={
                "email": "alex.flicker@cinematic.io",
                "password": "IncorrectPassword!"
            }
        )
        status1, res1, _ = router.dispatch(req1.method, req1.path, req1)
        self.assertEqual(status1, 401)
        self.assertEqual(res1.get("error", {}).get("code"), "INVALID_CREDENTIALS")

        # 2. Non-existent account
        req2 = DummyRequest(
            method="POST",
            path="/api/v1/auth/login",
            body={
                "email": "ghost.user@flicker.tv",
                "password": "Password123!"
            }
        )
        status2, res2, _ = router.dispatch(req2.method, req2.path, req2)
        self.assertEqual(status2, 401)
        self.assertEqual(res2.get("error", {}).get("code"), "INVALID_CREDENTIALS")
        print("  ✓ Invalid login credential handling (401 INVALID_CREDENTIALS) verified.")

    def test_05_expired_session(self):
        """Verifies access with an expired token is blocked with 401 TOKEN_EXPIRED."""
        # Sign token that expired 60 seconds ago
        expired_token = sign_jwt(
            {"sub": "user-demo-alex-001", "email": "alex.flicker@cinematic.io", "role": "subscriber"},
            expires_in_seconds=-60
        )

        req = DummyRequest(
            method="GET",
            path="/api/v1/auth/me",
            headers={"Authorization": f"Bearer {expired_token}"}
        )
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 401)
        self.assertFalse(res.get("success"))
        self.assertEqual(res.get("error", {}).get("code"), "TOKEN_EXPIRED")
        print("  ✓ Expired session rejection (401 TOKEN_EXPIRED) verified.")

    def test_06_refresh_token_and_rotation(self):
        """Verifies exchanging refresh token generates new pair, and old refresh token is invalidated."""
        # Login first to get initial refresh token
        req_login = DummyRequest(
            method="POST",
            path="/api/v1/auth/login",
            body={"email": "alex.flicker@cinematic.io", "password": "Password123!"}
        )
        _, login_res, _ = router.dispatch(req_login.method, req_login.path, req_login)
        initial_refresh_token = login_res["data"]["refreshToken"]

        # Call /refresh with valid token
        req_refresh = DummyRequest(
            method="POST",
            path="/api/v1/auth/refresh",
            body={"refreshToken": initial_refresh_token}
        )
        status_refresh, refresh_res, _ = router.dispatch(req_refresh.method, req_refresh.path, req_refresh)

        self.assertEqual(status_refresh, 200)
        new_data = refresh_res.get("data", {})
        self.assertIn("accessToken", new_data)
        self.assertIn("refreshToken", new_data)
        new_refresh_token = new_data["refreshToken"]
        self.assertNotEqual(initial_refresh_token, new_refresh_token)

        # Re-using the old refresh token must be rejected (Token Rotation & Theft Detection)
        req_reuse = DummyRequest(
            method="POST",
            path="/api/v1/auth/refresh",
            body={"refreshToken": initial_refresh_token}
        )
        status_reuse, reuse_res, _ = router.dispatch(req_reuse.method, req_reuse.path, req_reuse)
        self.assertEqual(status_reuse, 401)
        self.assertEqual(reuse_res.get("error", {}).get("code"), "TOKEN_INVALID")
        print("  ✓ Refresh token rotation and reuse prevention verified.")

    def test_07_logout_and_revocation_blacklist(self):
        """Verifies logout invalidates access token in revocation blacklist."""
        req_login = DummyRequest(
            method="POST",
            path="/api/v1/auth/login",
            body={"email": "alex.flicker@cinematic.io", "password": "Password123!"}
        )
        _, login_res, _ = router.dispatch(req_login.method, req_login.path, req_login)
        access_token = login_res["data"]["accessToken"]

        # 1. Access protected endpoint before logout
        req_me_before = DummyRequest(
            method="GET",
            path="/api/v1/auth/me",
            headers={"Authorization": f"Bearer {access_token}"}
        )
        status_before, res_before, _ = router.dispatch(req_me_before.method, req_me_before.path, req_me_before)
        self.assertEqual(status_before, 200)
        self.assertEqual(res_before["data"]["user"]["email"], "alex.flicker@cinematic.io")

        # 2. Call logout
        req_logout = DummyRequest(
            method="POST",
            path="/api/v1/auth/logout",
            headers={"Authorization": f"Bearer {access_token}"}
        )
        status_logout, logout_res, _ = router.dispatch(req_logout.method, req_logout.path, req_logout)
        self.assertEqual(status_logout, 200)
        self.assertTrue(is_token_revoked(access_token))

        # 3. Access protected endpoint AFTER logout with the same token
        req_me_after = DummyRequest(
            method="GET",
            path="/api/v1/auth/me",
            headers={"Authorization": f"Bearer {access_token}"}
        )
        status_after, res_after, _ = router.dispatch(req_me_after.method, req_me_after.path, req_me_after)
        self.assertEqual(status_after, 401)
        self.assertEqual(res_after.get("error", {}).get("code"), "TOKEN_INVALID")
        print("  ✓ Logout and token revocation blacklist verified.")

    def test_08_unauthorized_access_protection(self):
        """Verifies protected endpoints require valid Bearer token."""
        # Missing Authorization header
        req1 = DummyRequest(method="GET", path="/api/v1/auth/me")
        status1, res1, _ = router.dispatch(req1.method, req1.path, req1)
        self.assertEqual(status1, 401)
        self.assertEqual(res1.get("error", {}).get("code"), "MISSING_AUTH_HEADER")

        # Malformed Authorization header
        req2 = DummyRequest(method="GET", path="/api/v1/auth/me", headers={"Authorization": "Basic dXNlcjpwYXNz"})
        status2, res2, _ = router.dispatch(req2.method, req2.path, req2)
        self.assertEqual(status2, 401)
        self.assertEqual(res2.get("error", {}).get("code"), "INVALID_AUTH_FORMAT")

        # Forged / Tampered token
        req3 = DummyRequest(method="GET", path="/api/v1/auth/me", headers={"Authorization": "Bearer forged.token.signature"})
        status3, res3, _ = router.dispatch(req3.method, req3.path, req3)
        self.assertEqual(status3, 401)
        self.assertEqual(res3.get("error", {}).get("code"), "TOKEN_INVALID")
        print("  ✓ Unauthorized access protection verified.")

    def test_09_password_reset_flow(self):
        """Verifies forgot-password and reset-password flow, updating credentials and invalidating old password."""
        email = "alex.flicker@cinematic.io"
        
        # 1. Request password reset
        req_forgot = DummyRequest(
            method="POST",
            path="/api/v1/auth/forgot-password",
            body={"email": email}
        )
        status_f, res_f, _ = router.dispatch(req_forgot.method, req_forgot.path, req_forgot)
        self.assertEqual(status_f, 200)
        reset_token = res_f.get("data", {}).get("resetToken")
        self.assertTrue(bool(reset_token))

        # 2. Reset password using valid token
        new_pass = "BrandNewSecret2026!"
        req_reset = DummyRequest(
            method="POST",
            path="/api/v1/auth/reset-password",
            body={"token": reset_token, "newPassword": new_pass}
        )
        status_r, res_r, _ = router.dispatch(req_reset.method, req_reset.path, req_reset)
        self.assertEqual(status_r, 200)

        # 3. Old password must now fail
        req_old_login = DummyRequest(
            method="POST",
            path="/api/v1/auth/login",
            body={"email": email, "password": "Password123!"}
        )
        status_old, _, _ = router.dispatch(req_old_login.method, req_old_login.path, req_old_login)
        self.assertEqual(status_old, 401)

        # 4. New password must succeed
        req_new_login = DummyRequest(
            method="POST",
            path="/api/v1/auth/login",
            body={"email": email, "password": new_pass}
        )
        status_new, res_new, _ = router.dispatch(req_new_login.method, req_new_login.path, req_new_login)
        self.assertEqual(status_new, 200)
        self.assertTrue(res_new.get("success"))

        # 5. Token reuse must be rejected
        status_reused, _, _ = router.dispatch(req_reset.method, req_reset.path, req_reset)
        self.assertEqual(status_reused, 401)
        print("  ✓ Password reset flow and credential rotation verified.")

    def test_10_input_validation(self):
        """Verifies schema validation blocks malformed email and short passwords with 422 VALIDATION_ERROR."""
        # Short password (< 8 chars)
        req_short = DummyRequest(
            method="POST",
            path="/api/v1/auth/register",
            body={"email": "short@flicker.tv", "password": "short"}
        )
        status_s, res_s, _ = router.dispatch(req_short.method, req_short.path, req_short)
        self.assertEqual(status_s, 422)
        self.assertEqual(res_s.get("error", {}).get("code"), "VALIDATION_ERROR")

        # Malformed email
        req_bad_email = DummyRequest(
            method="POST",
            path="/api/v1/auth/register",
            body={"email": "not-an-email", "password": "ValidPassword123!"}
        )
        status_b, res_b, _ = router.dispatch(req_bad_email.method, req_bad_email.path, req_bad_email)
        self.assertEqual(status_b, 422)
        self.assertEqual(res_b.get("error", {}).get("code"), "VALIDATION_ERROR")
        print("  ✓ Input validation (422 VALIDATION_ERROR) verified.")

    def test_11_live_http_server_end_to_end_flow(self):
        """Spins up a live HTTP server on port 18081 and performs end-to-end authentication via network requests."""
        test_port = 18081
        server = create_server(host="127.0.0.1", port=test_port)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        time.sleep(0.1)

        base_url = f"http://127.0.0.1:{test_port}"
        try:
            # 1. Register via HTTP POST
            reg_url = f"{base_url}/api/v1/auth/register"
            reg_body = json.dumps({
                "email": "live.tester@cinematic.io",
                "password": "LivePassword2026!",
                "name": "Live Tester"
            }).encode('utf-8')
            reg_req = urllib.request.Request(reg_url, data=reg_body, headers={"Content-Type": "application/json"}, method="POST")
            with urllib.request.urlopen(reg_req) as resp:
                self.assertEqual(resp.status, 201)
                reg_json = json.loads(resp.read().decode('utf-8'))
                access_token = reg_json["data"]["accessToken"]

            # 2. Access /api/v1/auth/me via HTTP GET with Bearer token
            me_url = f"{base_url}/api/v1/auth/me"
            me_req = urllib.request.Request(me_url, headers={"Authorization": f"Bearer {access_token}"}, method="GET")
            with urllib.request.urlopen(me_req) as resp:
                self.assertEqual(resp.status, 200)
                me_json = json.loads(resp.read().decode('utf-8'))
                self.assertEqual(me_json["data"]["user"]["email"], "live.tester@cinematic.io")

            # 3. Logout via HTTP POST
            logout_url = f"{base_url}/api/v1/auth/logout"
            logout_req = urllib.request.Request(logout_url, headers={"Authorization": f"Bearer {access_token}"}, method="POST")
            with urllib.request.urlopen(logout_req) as resp:
                self.assertEqual(resp.status, 200)

            # 4. Access /api/v1/auth/me again via HTTP GET -> Must return 401 Unauthorized
            me_req_after = urllib.request.Request(me_url, headers={"Authorization": f"Bearer {access_token}"}, method="GET")
            with self.assertRaises(urllib.error.HTTPError) as ctx:
                urllib.request.urlopen(me_req_after)
            self.assertEqual(ctx.exception.code, 401)
            err_body = json.loads(ctx.exception.read().decode('utf-8'))
            self.assertEqual(err_body.get("error", {}).get("code"), "TOKEN_INVALID")

            print(f"  ✓ Live HTTP Server E2E authentication verified on {base_url}.")
        finally:
            server.shutdown()
            server.server_close()

if __name__ == "__main__":
    print("\n" + "=" * 50)
    print("RUNNING FLICKER BACKEND AUTHENTICATION TEST SUITE")
    print("=" * 50)
    unittest.main(verbosity=2)
