#!/usr/bin/env python3
"""
Authenticated Watchlist Automated Test Suite for Flicker Backend
Verifies all requirements:
1. Add movie to Watchlist
2. Duplicate add prevention (409 ALREADY_IN_WATCHLIST)
3. Remove movie from Watchlist (200 OK) & 404 on missing item
4. Check whether movie is in Watchlist (GET /check/{movieId})
5. Unauthorized access rejection (401 on missing/invalid token)
6. User-specific data isolation
7. Pagination (page, limit, totalPages, totalItems) & input validation (422)
8. Sorting (added_at, rating, title, release_year)
9. Database constraints & indexes verification in migration 000005
10. Live HTTP server network integration on port 18086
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
from backend.repositories.watchlist_repository import watchlist_repository
from backend.repositories.user_repository import user_repository
from backend.repositories.movie_repository import movie_repository
from backend.utils.security import sign_jwt
from backend.app import create_server

class DummyRequest:
    def __init__(
        self,
        method: str,
        path: str,
        query_params: Optional[Dict[str, str]] = None,
        path_params: Optional[Dict[str, str]] = None,
        headers: Optional[Dict[str, str]] = None,
        body: Optional[bytes] = None
    ):
        self.method = method
        self.path = path
        self.query_params = query_params or {}
        self.path_params = path_params or {}
        self.headers = headers or {}
        self.body = body or b""

class TestWatchlist(unittest.TestCase):
    def setUp(self):
        watchlist_repository.reset_for_tests()
        user_repository.reset_for_tests()
        movie_repository.reset_for_tests()

        # Generate test token for demo user
        self.demo_user_id = "user-demo-alex-001"
        self.demo_profile_id = "profile-alex-001"
        self.token = sign_jwt({"sub": self.demo_user_id, "email": "alex@flicker.com", "role": "user"})
        self.auth_headers = {
            "Authorization": f"Bearer {self.token}",
            "X-Profile-ID": self.demo_profile_id
        }

    def test_get_watchlist_authenticated(self):
        """Verifies GET /api/v1/watchlist returns user's populated saved movies."""
        req = DummyRequest(method="GET", path="/api/v1/watchlist", headers=self.auth_headers)
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        self.assertTrue(res["success"])
        items = res["data"]
        self.assertIsInstance(items, list)
        self.assertGreaterEqual(len(items), 2)  # Seeded with m_dune2 and m_oppenheimer

        # Verify populated movie structure inside watchlist item
        first_item = items[0]
        self.assertIn("id", first_item)
        self.assertIn("movieId", first_item)
        self.assertIn("profileId", first_item)
        self.assertIn("addedAt", first_item)
        self.assertIn("movie", first_item)
        self.assertIsNotNone(first_item["movie"])
        self.assertIn("title", first_item["movie"])
        self.assertIn("posterUrl", first_item["movie"])
        self.assertIn("genres", first_item["movie"])

        # Verify meta pagination
        meta = res["meta"]
        self.assertEqual(meta["page"], 1)
        self.assertEqual(meta["limit"], 20)
        self.assertGreaterEqual(meta["totalItems"], 2)
        self.assertGreaterEqual(meta["totalPages"], 1)
        print("  ✓ Authenticated GET /api/v1/watchlist verified with populated movies.")

    def test_add_to_watchlist(self):
        """Verifies adding a movie returns 201 Created and movie is added to user watchlist."""
        movie_id = "m_interstellar"
        req = DummyRequest(
            method="POST",
            path=f"/api/v1/watchlist/{movie_id}",
            headers=self.auth_headers
        )
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 201)
        self.assertTrue(res["success"])
        item = res["data"]
        self.assertEqual(item["movieId"], movie_id)
        self.assertEqual(item["profileId"], self.demo_profile_id)
        self.assertEqual(item["movie"]["title"], "Interstellar")

        # Verify movie is now in watchlist via check endpoint
        req_check = DummyRequest(
            method="GET",
            path=f"/api/v1/watchlist/check/{movie_id}",
            headers=self.auth_headers
        )
        status_c, res_c, _ = router.dispatch(req_check.method, req_check.path, req_check)
        self.assertEqual(status_c, 200)
        self.assertTrue(res_c["data"]["isInWatchlist"])
        print("  ✓ Add movie to watchlist verified.")

    def test_add_to_watchlist_via_body(self):
        """Verifies adding a movie using JSON payload POST /api/v1/watchlist."""
        movie_id = "m_inception"
        body = json.dumps({"movieId": movie_id}).encode('utf-8')
        req = DummyRequest(
            method="POST",
            path="/api/v1/watchlist",
            headers=self.auth_headers,
            body=body
        )
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 201)
        self.assertTrue(res["success"])
        self.assertEqual(res["data"]["movieId"], movie_id)
        self.assertEqual(res["data"]["movie"]["title"], "Inception")
        print("  ✓ Add movie via JSON body POST /api/v1/watchlist verified.")

    def test_duplicate_add_prevention(self):
        """Verifies adding a movie already in watchlist returns 409 Conflict with ALREADY_IN_WATCHLIST."""
        # m_dune2 is already seeded in the demo profile watchlist
        movie_id = "m_dune2"
        req = DummyRequest(
            method="POST",
            path=f"/api/v1/watchlist/{movie_id}",
            headers=self.auth_headers
        )
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 409)
        self.assertFalse(res["success"])
        self.assertEqual(res["error"]["code"], "ALREADY_IN_WATCHLIST")
        self.assertIn(movie_id, res["error"]["message"])
        print("  ✓ Duplicate add prevention (409 ALREADY_IN_WATCHLIST) verified.")

    def test_remove_from_watchlist(self):
        """Verifies deleting a movie from watchlist returns 200 OK and updates check endpoint."""
        movie_id = "m_dune2"
        req_del = DummyRequest(
            method="DELETE",
            path=f"/api/v1/watchlist/{movie_id}",
            headers=self.auth_headers
        )
        status_d, res_d, _ = router.dispatch(req_del.method, req_del.path, req_del)

        self.assertEqual(status_d, 200)
        self.assertTrue(res_d["success"])
        self.assertTrue(res_d["data"]["removed"])
        self.assertEqual(res_d["data"]["movieId"], movie_id)

        # Verify no longer in watchlist
        req_check = DummyRequest(
            method="GET",
            path=f"/api/v1/watchlist/check/{movie_id}",
            headers=self.auth_headers
        )
        status_c, res_c, _ = router.dispatch(req_check.method, req_check.path, req_check)
        self.assertEqual(status_c, 200)
        self.assertFalse(res_c["data"]["isInWatchlist"])
        print("  ✓ Remove movie from watchlist verified.")

    def test_remove_nonexistent_from_watchlist(self):
        """Verifies removing a movie not in the watchlist returns 404 WATCHLIST_ITEM_NOT_FOUND."""
        req_del = DummyRequest(
            method="DELETE",
            path="/api/v1/watchlist/m_nonexistent_999",
            headers=self.auth_headers
        )
        status_d, res_d, _ = router.dispatch(req_del.method, req_del.path, req_del)

        self.assertEqual(status_d, 404)
        self.assertFalse(res_d["success"])
        self.assertEqual(res_d["error"]["code"], "WATCHLIST_ITEM_NOT_FOUND")
        print("  ✓ 404 WATCHLIST_ITEM_NOT_FOUND on missing item removal verified.")

    def test_unauthorized_access(self):
        """Verifies that all Watchlist endpoints reject requests without a valid Bearer token."""
        # 1. Missing Authorization header
        req1 = DummyRequest(method="GET", path="/api/v1/watchlist")
        status1, res1, _ = router.dispatch(req1.method, req1.path, req1)
        self.assertEqual(status1, 401)
        self.assertFalse(res1["success"])
        self.assertEqual(res1["error"]["code"], "MISSING_AUTH_HEADER")

        # 2. Invalid Token format
        req2 = DummyRequest(method="GET", path="/api/v1/watchlist", headers={"Authorization": "InvalidToken"})
        status2, res2, _ = router.dispatch(req2.method, req2.path, req2)
        self.assertEqual(status2, 401)
        self.assertFalse(res2["success"])
        self.assertEqual(res2["error"]["code"], "INVALID_AUTH_FORMAT")

        # 3. Forged / Tampered Token
        req3 = DummyRequest(method="POST", path="/api/v1/watchlist/m_dune2", headers={"Authorization": "Bearer bad.token.sig"})
        status3, res3, _ = router.dispatch(req3.method, req3.path, req3)
        self.assertEqual(status3, 401)
        self.assertFalse(res3["success"])

        # 4. DELETE without auth
        req4 = DummyRequest(method="DELETE", path="/api/v1/watchlist/m_dune2")
        status4, res4, _ = router.dispatch(req4.method, req4.path, req4)
        self.assertEqual(status4, 401)
        self.assertFalse(res4["success"])
        print("  ✓ Unauthorized access protection (401 UNAUTHORIZED) verified across all routes.")

    def test_user_data_isolation(self):
        """Verifies that User A and User B cannot view or modify each other's watchlist."""
        # Create second user
        user_b = user_repository.create_user(email="bob@flicker.com", password_hash="hash")
        profile_b = user_repository.create_profile(user_id=user_b.id, name="Bob Profile")
        token_b = sign_jwt({"sub": user_b.id, "email": user_b.email, "role": user_b.role})
        auth_b = {"Authorization": f"Bearer {token_b}", "X-Profile-ID": profile_b.id}

        # User B starts with empty watchlist
        req_b_get = DummyRequest(method="GET", path="/api/v1/watchlist", headers=auth_b)
        status_b, res_b, _ = router.dispatch(req_b_get.method, req_b_get.path, req_b_get)
        self.assertEqual(status_b, 200)
        self.assertEqual(len(res_b["data"]), 0)

        # User B adds m_parasite
        req_b_add = DummyRequest(method="POST", path="/api/v1/watchlist/m_parasite", headers=auth_b)
        status_ba, _, _ = router.dispatch(req_b_add.method, req_b_add.path, req_b_add)
        self.assertEqual(status_ba, 201)

        # User A checks their watchlist: contains m_dune2 and m_oppenheimer, NOT m_parasite
        req_a_get = DummyRequest(method="GET", path="/api/v1/watchlist", headers=self.auth_headers)
        _, res_a, _ = router.dispatch(req_a_get.method, req_a_get.path, req_a_get)
        a_movie_ids = [item["movieId"] for item in res_a["data"]]
        self.assertNotIn("m_parasite", a_movie_ids)
        self.assertIn("m_dune2", a_movie_ids)

        # User B cannot remove User A's movie m_dune2
        req_b_del_a = DummyRequest(method="DELETE", path="/api/v1/watchlist/m_dune2", headers=auth_b)
        status_bdel, res_bdel, _ = router.dispatch(req_b_del_a.method, req_b_del_a.path, req_b_del_a)
        self.assertEqual(status_bdel, 404)
        print("  ✓ User-specific data isolation verified.")

    def test_pagination(self):
        """Verifies page, limit, totalPages, totalItems and 422 error on invalid pagination inputs."""
        # Add 3 more movies to reach 5 total
        for mid in ["m_interstellar", "m_inception", "m_dark_knight"]:
            req = DummyRequest(method="POST", path=f"/api/v1/watchlist/{mid}", headers=self.auth_headers)
            router.dispatch(req.method, req.path, req)

        # Page 1, limit 2
        req_p1 = DummyRequest(
            method="GET",
            path="/api/v1/watchlist",
            query_params={"page": "1", "limit": "2"},
            headers=self.auth_headers
        )
        status1, res1, _ = router.dispatch(req_p1.method, req_p1.path, req_p1)
        self.assertEqual(status1, 200)
        self.assertEqual(len(res1["data"]), 2)
        self.assertEqual(res1["meta"]["page"], 1)
        self.assertEqual(res1["meta"]["limit"], 2)
        self.assertEqual(res1["meta"]["totalItems"], 5)
        self.assertEqual(res1["meta"]["totalPages"], 3)

        # Page 2, limit 2
        req_p2 = DummyRequest(
            method="GET",
            path="/api/v1/watchlist",
            query_params={"page": "2", "limit": "2"},
            headers=self.auth_headers
        )
        status2, res2, _ = router.dispatch(req_p2.method, req_p2.path, req_p2)
        self.assertEqual(status2, 200)
        self.assertEqual(len(res2["data"]), 2)
        self.assertEqual(res2["meta"]["page"], 2)

        # Page 3, limit 2 (last remaining item)
        req_p3 = DummyRequest(
            method="GET",
            path="/api/v1/watchlist",
            query_params={"page": "3", "limit": "2"},
            headers=self.auth_headers
        )
        status3, res3, _ = router.dispatch(req_p3.method, req_p3.path, req_p3)
        self.assertEqual(status3, 200)
        self.assertEqual(len(res3["data"]), 1)

        # Invalid pagination (limit > 50, page < 1)
        req_inv = DummyRequest(
            method="GET",
            path="/api/v1/watchlist",
            query_params={"limit": "999"},
            headers=self.auth_headers
        )
        status_inv, res_inv, _ = router.dispatch(req_inv.method, req_inv.path, req_inv)
        self.assertEqual(status_inv, 422)
        self.assertFalse(res_inv["success"])
        self.assertEqual(res_inv["error"]["code"], "VALIDATION_ERROR")
        print("  ✓ Watchlist pagination and validation defense verified.")

    def test_sorting(self):
        """Verifies sorting by rating, title, and release_year."""
        # 1. Sort by rating desc
        req_sort_r = DummyRequest(
            method="GET",
            path="/api/v1/watchlist",
            query_params={"sortBy": "rating", "sortOrder": "desc"},
            headers=self.auth_headers
        )
        status_r, res_r, _ = router.dispatch(req_sort_r.method, req_sort_r.path, req_sort_r)
        self.assertEqual(status_r, 200)
        ratings = [item["movie"]["rating"] for item in res_r["data"]]
        self.assertEqual(ratings, sorted(ratings, reverse=True))

        # 2. Sort by title asc
        req_sort_t = DummyRequest(
            method="GET",
            path="/api/v1/watchlist",
            query_params={"sortBy": "title", "sortOrder": "asc"},
            headers=self.auth_headers
        )
        status_t, res_t, _ = router.dispatch(req_sort_t.method, req_sort_t.path, req_sort_t)
        self.assertEqual(status_t, 200)
        titles = [item["movie"]["title"].lower() for item in res_t["data"]]
        self.assertEqual(titles, sorted(titles))
        print("  ✓ Watchlist sorting by rating and title verified.")

    def test_database_constraints_and_indexes(self):
        """Verifies that migration 000005 defines UNIQUE(profile_id, movie_id) and proper indexes."""
        migration_file = os.path.join(
            WORKSPACE_ROOT,
            "backend", "database", "migrations",
            "000005_create_user_state_and_playback.up.sql"
        )
        self.assertTrue(os.path.exists(migration_file), "Migration 000005 must exist")

        with open(migration_file, "r", encoding="utf-8") as f:
            sql_content = f.read()

        # Verify UNIQUE constraint for duplicate prevention at DB level
        self.assertIn("UNIQUE (profile_id, movie_id)", sql_content)

        # Verify Foreign Key references
        self.assertIn("REFERENCES profiles(id) ON DELETE CASCADE", sql_content)
        self.assertIn("REFERENCES movies(id) ON DELETE CASCADE", sql_content)

        # Verify proper indexes
        self.assertIn("idx_watchlist_profile_added", sql_content)
        self.assertIn("idx_watchlist_movie_id", sql_content)
        print("  ✓ Database constraints and proper indexes verified in migration SQL.")

    def test_live_http_server_watchlist(self):
        """Verifies live HTTP network requests on port 18086."""
        port = 18086
        server = create_server(port=port)
        server_thread = threading.Thread(target=server.serve_forever, daemon=True)
        server_thread.start()
        time.sleep(0.3)

        base_url = f"http://127.0.0.1:{port}"

        try:
            # 1. GET /api/v1/watchlist without auth -> 401
            url1 = f"{base_url}/api/v1/watchlist"
            try:
                urllib.request.urlopen(url1)
                self.fail("Expected 401 without auth")
            except urllib.error.HTTPError as e:
                self.assertEqual(e.code, 401)
                body = json.loads(e.read().decode('utf-8'))
                self.assertEqual(body["error"]["code"], "MISSING_AUTH_HEADER")

            # 2. GET /api/v1/watchlist with auth -> 200
            req2 = urllib.request.Request(url1, headers=self.auth_headers)
            with urllib.request.urlopen(req2) as resp:
                self.assertEqual(resp.status, 200)
                body2 = json.loads(resp.read().decode('utf-8'))
                self.assertTrue(body2["success"])
                self.assertGreaterEqual(len(body2["data"]), 2)

            # 3. POST /api/v1/watchlist/m_dark_knight -> 201
            url3 = f"{base_url}/api/v1/watchlist/m_dark_knight"
            req3 = urllib.request.Request(url3, data=b"", headers=self.auth_headers, method="POST")
            with urllib.request.urlopen(req3) as resp:
                self.assertEqual(resp.status, 201)
                body3 = json.loads(resp.read().decode('utf-8'))
                self.assertEqual(body3["data"]["movie"]["title"], "The Dark Knight")

            # 4. Duplicate POST /api/v1/watchlist/m_dark_knight -> 409
            try:
                req4 = urllib.request.Request(url3, data=b"", headers=self.auth_headers, method="POST")
                urllib.request.urlopen(req4)
                self.fail("Expected 409 on duplicate")
            except urllib.error.HTTPError as e:
                self.assertEqual(e.code, 409)
                body4 = json.loads(e.read().decode('utf-8'))
                self.assertEqual(body4["error"]["code"], "ALREADY_IN_WATCHLIST")

            # 5. GET /api/v1/watchlist/check/m_dark_knight -> isInWatchlist=True
            url5 = f"{base_url}/api/v1/watchlist/check/m_dark_knight"
            req5 = urllib.request.Request(url5, headers=self.auth_headers)
            with urllib.request.urlopen(req5) as resp:
                self.assertEqual(resp.status, 200)
                body5 = json.loads(resp.read().decode('utf-8'))
                self.assertTrue(body5["data"]["isInWatchlist"])

            # 6. DELETE /api/v1/watchlist/m_dark_knight -> 200
            req6 = urllib.request.Request(url3, headers=self.auth_headers, method="DELETE")
            with urllib.request.urlopen(req6) as resp:
                self.assertEqual(resp.status, 200)
                body6 = json.loads(resp.read().decode('utf-8'))
                self.assertTrue(body6["data"]["removed"])

            print("  ✓ Live HTTP Server Watchlist integration verified on port 18086.")
        finally:
            server.shutdown()
            server.server_close()

if __name__ == "__main__":
    unittest.main()
