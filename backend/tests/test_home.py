#!/usr/bin/env python3
"""
Home Feed Automated Test Suite for Flicker Backend
Verifies all requirements:
1. Consolidated Home Feed structure (Featured, Hero Carousel, Trending, Popular, Top Rated, New Releases, Genre sections)
2. In-memory TTL Caching, ETag calculation, cache HIT/MISS tracking, and cache bypass (?refresh=true)
3. Paginated Section endpoints (/home/trending, /home/popular, /home/top-rated, /home/new-releases)
4. Genre Sections and single Genre Section feed (/home/genres/{id})
5. Error handling (404 on unknown genre, 422 on invalid pagination)
6. Live HTTP server network integration on port 18083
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
from backend.repositories.movie_repository import movie_repository
from backend.utils.cache import home_cache
from backend.app import create_server

class DummyRequest:
    def __init__(
        self,
        method: str,
        path: str,
        query_params: Optional[Dict[str, str]] = None,
        path_params: Optional[Dict[str, str]] = None,
        headers: Optional[Dict[str, str]] = None
    ):
        self.method = method
        self.path = path
        self.query_params = query_params or {}
        self.path_params = path_params or {}
        self.headers = headers or {}
        self.body = None
        self.user = None
        self.profile_id = None
        self.client_ip = "127.0.0.1"

class TestHomeFeedSuite(unittest.TestCase):
    def setUp(self):
        movie_repository.reset_for_tests()
        home_cache.clear()

    def test_01_home_feed_consolidated_structure(self):
        """Verifies GET /api/v1/home returns all required sections in a single unified payload."""
        req = DummyRequest(method="GET", path="/api/v1/home")
        status, res, is_pub = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        self.assertTrue(res.get("success"))
        data = res.get("data", {})
        
        # 1. Featured title
        self.assertIn("featured", data)
        featured = data["featured"]
        self.assertIsNotNone(featured)
        self.assertTrue(featured.get("isFeatured"))
        self.assertEqual(featured.get("id"), "m_dune2")

        # 2. Hero Carousel (Featured + Trending up to 5 items)
        self.assertIn("heroCarousel", data)
        carousel = data["heroCarousel"]
        self.assertTrue(1 <= len(carousel) <= 5)
        self.assertEqual(carousel[0]["id"], "m_dune2")

        # 3. Trending list
        self.assertIn("trending", data)
        self.assertTrue(len(data["trending"]) > 0)

        # 4. Popular list
        self.assertIn("popular", data)
        self.assertTrue(len(data["popular"]) > 0)

        # 5. Top Rated list
        self.assertIn("topRated", data)
        self.assertTrue(len(data["topRated"]) > 0)
        self.assertGreaterEqual(data["topRated"][0]["rating"], 8.5)

        # 6. New Releases list
        self.assertIn("newReleases", data)
        self.assertTrue(len(data["newReleases"]) > 0)

        # 7. Genres list
        self.assertIn("genres", data)
        self.assertEqual(len(data["genres"]), 8)

        # 8. Genre Sections
        self.assertIn("genreSections", data)
        sections = data["genreSections"]
        self.assertTrue(len(sections) >= 3)
        for sec in sections:
            self.assertIn("genre", sec)
            self.assertIn("movies", sec)
            self.assertTrue(len(sec["movies"]) > 0)

        # 9. Meta envelope
        meta = res.get("meta", {})
        self.assertFalse(meta.get("cached"))
        self.assertIn("etag", meta)
        print("  ✓ Consolidated Home feed structure verified.")

    def test_02_home_feed_caching_and_bypass(self):
        """Verifies in-memory caching returns cached=True on repeat calls and supports ?refresh=true bypass."""
        # Call 1: Cache MISS
        req1 = DummyRequest(method="GET", path="/api/v1/home")
        s1, res1, _ = router.dispatch(req1.method, req1.path, req1)
        self.assertEqual(s1, 200)
        self.assertFalse(res1["meta"]["cached"])
        etag1 = res1["meta"]["etag"]

        # Call 2: Cache HIT
        req2 = DummyRequest(method="GET", path="/api/v1/home")
        s2, res2, _ = router.dispatch(req2.method, req2.path, req2)
        self.assertEqual(s2, 200)
        self.assertTrue(res2["meta"]["cached"])
        self.assertEqual(res2["meta"]["etag"], etag1)

        # Call 3: Cache Bypass via ?refresh=true
        req3 = DummyRequest(method="GET", path="/api/v1/home", query_params={"refresh": "true"})
        s3, res3, _ = router.dispatch(req3.method, req3.path, req3)
        self.assertEqual(s3, 200)
        self.assertFalse(res3["meta"]["cached"])
        print("  ✓ Home feed caching (TTL + ETag + bypass) verified.")

    def test_03_paginated_section_feeds(self):
        """Verifies individual section endpoints support pagination parameters (page, limit)."""
        # 1. Trending section
        req_tr = DummyRequest(method="GET", path="/api/v1/home/trending", query_params={"page": "1", "limit": "2"})
        s_tr, res_tr, _ = router.dispatch(req_tr.method, req_tr.path, req_tr)
        self.assertEqual(s_tr, 200)
        self.assertEqual(len(res_tr["data"]), 2)
        self.assertEqual(res_tr["meta"]["page"], 1)
        self.assertEqual(res_tr["meta"]["limit"], 2)
        self.assertEqual(res_tr["meta"]["totalItems"], 10)

        # 2. Popular section
        req_pop = DummyRequest(method="GET", path="/api/v1/home/popular", query_params={"page": "2", "limit": "2"})
        s_pop, res_pop, _ = router.dispatch(req_pop.method, req_pop.path, req_pop)
        self.assertEqual(s_pop, 200)
        self.assertEqual(len(res_pop["data"]), 2)
        self.assertEqual(res_pop["meta"]["page"], 2)

        # 3. Top Rated section
        req_top = DummyRequest(method="GET", path="/api/v1/home/top-rated", query_params={"page": "1", "limit": "3"})
        s_top, res_top, _ = router.dispatch(req_top.method, req_top.path, req_top)
        self.assertEqual(s_top, 200)
        self.assertEqual(len(res_top["data"]), 3)
        self.assertEqual(res_top["data"][0]["rating"], 9.0)

        # 4. New Releases section
        req_new = DummyRequest(method="GET", path="/api/v1/home/new-releases", query_params={"page": "1", "limit": "3"})
        s_new, res_new, _ = router.dispatch(req_new.method, req_new.path, req_new)
        self.assertEqual(s_new, 200)
        self.assertEqual(len(res_new["data"]), 3)
        print("  ✓ Individual paginated section feeds verified.")

    def test_04_genre_section_feed(self):
        """Verifies GET /api/v1/home/genres/{id} retrieves paginated movies for a target genre."""
        # Sci-Fi genre (878)
        req = DummyRequest(
            method="GET",
            path="/api/v1/home/genres/878",
            path_params={"id": "878"},
            query_params={"page": "1", "limit": "3"}
        )
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        data = res.get("data", {})
        self.assertEqual(data["genre"]["name"], "Sci-Fi")
        self.assertEqual(len(data["movies"]), 3)
        self.assertEqual(res["meta"]["page"], 1)
        self.assertEqual(res["meta"]["limit"], 3)
        print("  ✓ Genre section feed verified.")

    def test_05_error_handling_and_validation(self):
        """Verifies 404 NOT_FOUND on unknown genre ID and 422 VALIDATION_ERROR on malformed parameters."""
        # 1. Non-existent genre ID
        req_404 = DummyRequest(method="GET", path="/api/v1/home/genres/999999", path_params={"id": "999999"})
        s_404, res_404, _ = router.dispatch(req_404.method, req_404.path, req_404)
        self.assertEqual(s_404, 404)
        self.assertEqual(res_404.get("error", {}).get("code"), "GENRE_NOT_FOUND")

        # 2. Invalid page param
        req_bad = DummyRequest(method="GET", path="/api/v1/home/trending", query_params={"page": "-5"})
        s_bad, res_bad, _ = router.dispatch(req_bad.method, req_bad.path, req_bad)
        self.assertEqual(s_bad, 422)
        self.assertEqual(res_bad.get("error", {}).get("code"), "VALIDATION_ERROR")
        print("  ✓ Error handling and input validation verified.")

    def test_06_live_http_server_home_feed(self):
        """Spins up a live HTTP server on port 18083 and tests network request/response round-trip."""
        test_port = 18083
        server = create_server(host="127.0.0.1", port=test_port)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        time.sleep(0.1)

        base_url = f"http://127.0.0.1:{test_port}"
        try:
            # 1. HTTP GET /api/v1/home
            url_home = f"{base_url}/api/v1/home"
            with urllib.request.urlopen(url_home) as resp:
                self.assertEqual(resp.status, 200)
                body = json.loads(resp.read().decode('utf-8'))
                self.assertTrue(body["success"])
                self.assertIn("featured", body["data"])
                self.assertIn("trending", body["data"])

            # 2. HTTP GET /api/v1/home/trending?limit=2
            url_trend = f"{base_url}/api/v1/home/trending?limit=2"
            with urllib.request.urlopen(url_trend) as resp:
                self.assertEqual(resp.status, 200)
                body_t = json.loads(resp.read().decode('utf-8'))
                self.assertEqual(len(body_t["data"]), 2)

            print(f"  ✓ Live HTTP Server Home feed verified on {base_url}.")
        finally:
            server.shutdown()
            server.server_close()

if __name__ == "__main__":
    print("\n" + "=" * 50)
    print("RUNNING FLICKER HOME FEED TEST SUITE")
    print("=" * 50)
    unittest.main(verbosity=2)
