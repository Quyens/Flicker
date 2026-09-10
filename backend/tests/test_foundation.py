#!/usr/bin/env python3
"""
Flicker Backend Foundation Automated Test Suite
Verifies:
1. Settings and environment configuration
2. GET /health endpoint contract and schema
3. Router registration and dynamic route dispatching
4. Centralized error handling and envelope formatting
5. CORS and security headers
6. Rate limiter sliding window enforcement
7. JWT authentication middleware foundation
8. Live HTTP server request/response integration
"""

import json
import os
import sys
import threading
import time
import unittest
import urllib.request
import urllib.error

# Ensure workspace root is in python path
WORKSPACE_ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
if WORKSPACE_ROOT not in sys.path:
    sys.path.insert(0, WORKSPACE_ROOT)

from backend.config import settings
from backend.services.health_service import health_service
from backend.routes import router
from backend.middleware.rate_limit import RateLimiter
from backend.middleware.cors import apply_cors_headers
from backend.middleware.auth import authenticate_request
from backend.utils.security import sign_jwt
from backend.app import create_server, RequestContext

class TestBackendFoundation(unittest.TestCase):

    def test_01_environment_configuration(self):
        """Verifies settings load environment variables cleanly."""
        self.assertEqual(settings.APP_NAME, "Flicker Backend")
        self.assertIn(settings.ENV, ["development", "staging", "production"])
        self.assertEqual(settings.API_V1_PREFIX, "/api/v1")
        self.assertGreater(settings.PORT, 0)
        self.assertIsNotNone(settings.db_connection_url)
        print("  ✓ Environment configuration verified.")

    def test_02_health_service_contract(self):
        """Verifies health service returns expected schema format."""
        status = health_service.get_health_status()
        self.assertIn("status", status)
        self.assertIn(status["status"], ["healthy", "degraded"])
        self.assertIn("app", status)
        self.assertEqual(status["app"]["name"], settings.APP_NAME)
        self.assertIn("uptimeSeconds", status["app"])
        self.assertIn("database", status)
        self.assertIn("type", status["database"])
        print(f"  ✓ Health service contract verified (Status: {status['status']}, DB: {status['database']['type']}).")

    def test_03_router_health_endpoints(self):
        """Verifies GET /health and GET /api/v1/health routes dispatch successfully."""
        mock_req = RequestContext("GET", "/health", {}, {}, None, "127.0.0.1")
        
        status_code, payload, is_public = router.dispatch("GET", "/health", mock_req)
        self.assertEqual(status_code, 200)
        self.assertTrue(is_public)
        self.assertTrue(payload["success"])
        self.assertIsNone(payload["error"])
        self.assertIn("status", payload["data"])

        # Test api/v1/health
        status_code_v1, payload_v1, _ = router.dispatch("GET", "/api/v1/health", mock_req)
        self.assertEqual(status_code_v1, 200)
        self.assertTrue(payload_v1["success"])
        print("  ✓ Router /health and /api/v1/health dispatched successfully.")

    def test_04_router_404_handling(self):
        """Verifies unknown routes return structured 404 envelope."""
        mock_req = RequestContext("GET", "/api/v1/non_existent_route", {}, {}, None, "127.0.0.1")
        status_code, payload, is_public = router.dispatch("GET", "/api/v1/non_existent_route", mock_req)
        
        self.assertEqual(status_code, 404)
        self.assertFalse(payload["success"])
        self.assertIsNone(payload["data"])
        self.assertEqual(payload["error"]["code"], "NOT_FOUND")
        print("  ✓ Centralized 404 envelope verified.")

    def test_05_cors_headers(self):
        """Verifies CORS headers contain standard security policies."""
        headers = {}
        headers = apply_cors_headers(headers, origin="https://flicker.tv")
        
        self.assertIn("Access-Control-Allow-Origin", headers)
        self.assertIn("Access-Control-Allow-Methods", headers)
        self.assertIn("X-Content-Type-Options", headers)
        self.assertEqual(headers["X-Content-Type-Options"], "nosniff")
        print("  ✓ CORS and security headers verified.")

    def test_06_rate_limiter_enforcement(self):
        """Verifies sliding window rate limiter blocks requests exceeding quota."""
        limiter = RateLimiter()
        client_ip = "192.168.1.100"
        
        # Override limit to 3 for testing
        saved_limit = settings.RATE_LIMIT_ANONYMOUS
        settings.RATE_LIMIT_ANONYMOUS = 3
        try:
            # 3 allowed requests
            ok1, rem1, _ = limiter.is_allowed(client_ip)
            ok2, rem2, _ = limiter.is_allowed(client_ip)
            ok3, rem3, _ = limiter.is_allowed(client_ip)
            self.assertTrue(ok1 and ok2 and ok3)
            self.assertEqual(rem3, 0)
            
            # 4th request must be rejected
            ok4, rem4, _ = limiter.is_allowed(client_ip)
            self.assertFalse(ok4)
            self.assertEqual(rem4, 0)
        finally:
            settings.RATE_LIMIT_ANONYMOUS = saved_limit
        print("  ✓ Rate limiting sliding window enforcement verified.")

    def test_07_jwt_authentication_middleware(self):
        """Verifies token issuance, signature check, and auth middleware extraction."""
        test_payload = {
            "userId": "user_123",
            "email": "test@flicker.tv",
            "role": "subscriber"
        }
        valid_token = sign_jwt(test_payload, expires_in_seconds=300)
        
        # Valid Auth Header
        headers = {
            "Authorization": f"Bearer {valid_token}",
            "X-Profile-ID": "prof_456"
        }
        is_auth, claims, profile_id = authenticate_request(headers)
        self.assertTrue(is_auth)
        self.assertEqual(claims["userId"], "user_123")
        self.assertEqual(profile_id, "prof_456")

        # Expired or Tampered Token
        tampered_token = valid_token[:-4] + "fake"
        headers_tampered = {"Authorization": f"Bearer {tampered_token}"}
        is_auth_tampered, _, _ = authenticate_request(headers_tampered, optional=True)
        self.assertFalse(is_auth_tampered)
        print("  ✓ JWT Authentication middleware foundation verified.")

    def test_08_live_http_server_health_check(self):
        """Spins up a real background HTTP server and performs live GET /health request."""
        test_port = 18080
        server = create_server(host="127.0.0.1", port=test_port)
        
        server_thread = threading.Thread(target=server.serve_forever, daemon=True)
        server_thread.start()
        time.sleep(0.1) # Yield to allow server startup

        try:
            url = f"http://127.0.0.1:{test_port}/health"
            req = urllib.request.Request(url, headers={"Accept": "application/json"})
            with urllib.request.urlopen(req, timeout=3.0) as response:
                status_code = response.getcode()
                response_data = json.loads(response.read().decode('utf-8'))

                self.assertEqual(status_code, 200)
                self.assertTrue(response_data["success"])
                self.assertIsNotNone(response_data["data"])
                self.assertIn("status", response_data["data"])
                self.assertIn("app", response_data["data"])
                self.assertEqual(response_data["data"]["app"]["name"], settings.APP_NAME)
                
                # Check response headers
                self.assertEqual(response.headers.get("Access-Control-Allow-Origin"), "*")
                self.assertIsNotNone(response.headers.get("X-RateLimit-Limit"))
                self.assertIsNotNone(response.headers.get("X-RateLimit-Remaining"))
        finally:
            server.shutdown()
            server.server_close()
        print(f"  ✓ Live HTTP Server test passed: GET http://127.0.0.1:{test_port}/health returned 200 OK.")

if __name__ == "__main__":
    print("\n==================================================")
    print("RUNNING FLICKER BACKEND FOUNDATION TEST SUITE")
    print("==================================================")
    unittest.main(verbosity=2)
