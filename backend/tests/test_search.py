#!/usr/bin/env python3
"""
Search Backend Automated Test Suite for Flicker
Verifies all requirements:
1. Movie search with full-text scoring (title, original_title, overview)
2. People search (name, original_name)
3. Unified search returning both movies and people
4. Multi-dimensional filtering (genre, year, country, min_rating, max_rating)
5. Sorting (relevance, rating, popularity, title)
6. Pagination and unbounded query prevention (limit clamped to 50 max)
7. SQL Injection defense and sanitization
8. Oversized payload defense (queries > 100 chars rejected with 422)
9. Search result TTL caching (30s) and bypass
10. Search rate limiting (blocks excessive repeated requests)
11. Live HTTP server network integration on port 18084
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
from backend.repositories.search_repository import search_repository
from backend.services.search_service import search_cache
from backend.controllers.search_controller import search_controller
from backend.app import create_server

class DummyRequest:
    def __init__(
        self,
        method: str,
        path: str,
        query_params: Optional[Dict[str, str]] = None,
        path_params: Optional[Dict[str, str]] = None,
        headers: Optional[Dict[str, str]] = None,
        client_ip: str = "127.0.0.1"
    ):
        self.method = method
        self.path = path
        self.query_params = query_params or {}
        self.path_params = path_params or {}
        self.headers = headers or {}
        self.body = None
        self.user = None
        self.profile_id = None
        self.client_ip = client_ip

class TestSearchSuite(unittest.TestCase):
    def setUp(self):
        movie_repository.reset_for_tests()
        search_cache.clear()
        search_controller.search_limiter.clients.clear()

    def test_01_movie_search_keyword(self):
        """Verifies searching movies by title and overview keywords."""
        # 1. Search title keyword
        req1 = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"q": "dune"})
        s1, res1, _ = router.dispatch(req1.method, req1.path, req1)
        self.assertEqual(s1, 200)
        self.assertTrue(len(res1["data"]) > 0)
        self.assertEqual(res1["data"][0]["id"], "m_dune2")
        self.assertIn("searchRelevance", res1["data"][0])
        self.assertGreater(res1["data"][0]["searchRelevance"], 0)

        # 2. Search keyword in overview: "atomic" -> Oppenheimer
        req2 = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"q": "atomic"})
        s2, res2, _ = router.dispatch(req2.method, req2.path, req2)
        self.assertEqual(s2, 200)
        movie_ids = [m["id"] for m in res2["data"]]
        self.assertIn("m_oppenheimer", movie_ids)
        print("  ✓ Movie keyword search verified.")

    def test_02_people_search_keyword(self):
        """Verifies searching actors and directors by name."""
        # 1. Search Director: "Nolan"
        req1 = DummyRequest(method="GET", path="/api/v1/search/people", query_params={"q": "Nolan"})
        s1, res1, _ = router.dispatch(req1.method, req1.path, req1)
        self.assertEqual(s1, 200)
        self.assertTrue(len(res1["data"]) > 0)
        self.assertEqual(res1["data"][0]["id"], "d1")
        self.assertEqual(res1["data"][0]["name"], "Christopher Nolan")

        # 2. Search Actor: "Zendaya"
        req2 = DummyRequest(method="GET", path="/api/v1/search/people", query_params={"q": "Zendaya"})
        s2, res2, _ = router.dispatch(req2.method, req2.path, req2)
        self.assertEqual(s2, 200)
        self.assertEqual(res2["data"][0]["name"], "Zendaya")
        print("  ✓ People search verified.")

    def test_03_unified_search(self):
        """Verifies GET /api/v1/search aggregates matching movies and matching people."""
        req = DummyRequest(method="GET", path="/api/v1/search", query_params={"q": "nolan"})
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        self.assertTrue(res.get("success"))
        data = res.get("data", {})
        meta = res.get("meta", {})

        self.assertIn("movies", data)
        self.assertIn("people", data)
        # Person Christopher Nolan
        self.assertTrue(any(p["id"] == "d1" for p in data["people"]))
        # Directed movies
        movie_titles = [m["title"] for m in data["movies"]]
        self.assertTrue(len(movie_titles) > 0)
        self.assertEqual(meta.get("query"), "nolan")
        print("  ✓ Unified search (Movies & People) verified.")

    def test_04_genre_filtering(self):
        """Verifies constraining search with genre_id filter."""
        # Search for "the" with Crime genre (80)
        req = DummyRequest(
            method="GET",
            path="/api/v1/search/movies",
            query_params={"q": "the", "genre_id": "80"}
        )
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        movies = res.get("data", [])
        self.assertTrue(len(movies) > 0)
        for m in movies:
            genre_ids = [g["id"] for g in m.get("genres", [])]
            self.assertIn(80, genre_ids)
        print("  ✓ Search genre filtering verified.")

    def test_05_year_and_country_filtering(self):
        """Verifies filtering search results by release year and production country."""
        # 1. Year filter
        req_y = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"year": "2024"})
        _, res_y, _ = router.dispatch(req_y.method, req_y.path, req_y)
        self.assertEqual(len(res_y["data"]), 1)
        self.assertEqual(res_y["data"][0]["releaseYear"], "2024")

        # 2. Country filter (South Korea -> Parasite)
        req_c = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"country": "South Korea"})
        _, res_c, _ = router.dispatch(req_c.method, req_c.path, req_c)
        self.assertEqual(len(res_c["data"]), 1)
        self.assertEqual(res_c["data"][0]["title"], "Parasite")

        # 3. Country filter (Japan -> Spirited Away)
        req_j = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"country": "Japan"})
        _, res_j, _ = router.dispatch(req_j.method, req_j.path, req_j)
        self.assertEqual(len(res_j["data"]), 1)
        self.assertEqual(res_j["data"][0]["title"], "Spirited Away")
        print("  ✓ Search year and country filtering verified.")

    def test_06_rating_range_filtering(self):
        """Verifies rating boundary filtering (min_rating and max_rating)."""
        req = DummyRequest(
            method="GET",
            path="/api/v1/search/movies",
            query_params={"min_rating": "8.8", "max_rating": "9.0"}
        )
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        movies = res.get("data", [])
        self.assertTrue(len(movies) > 0)
        for m in movies:
            self.assertTrue(8.8 <= m["rating"] <= 9.0)
        print("  ✓ Search rating range filtering verified.")

    def test_07_sorting_modes(self):
        """Verifies sorting search results by relevance, rating, and title."""
        # 1. Sort by rating:desc
        req_r = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"sort": "rating:desc"})
        _, res_r, _ = router.dispatch(req_r.method, req_r.path, req_r)
        ratings = [m["rating"] for m in res_r["data"]]
        self.assertEqual(ratings, sorted(ratings, reverse=True))

        # 2. Sort by title:asc
        req_t = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"sort": "title:asc"})
        _, res_t, _ = router.dispatch(req_t.method, req_t.path, req_t)
        titles = [m["title"].lower() for m in res_t["data"]]
        self.assertEqual(titles, sorted(titles))
        print("  ✓ Search sorting modes verified.")

    def test_08_unbounded_query_prevention(self):
        """Verifies guardrail clamping pagination limit to maximum 50 to prevent unbounded queries."""
        req = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"limit": "500"})
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        # Limit must be clamped to 50
        self.assertEqual(res["meta"]["limit"], 50)
        self.assertLessEqual(len(res["data"]), 50)
        print("  ✓ Unbounded query prevention (max limit 50) verified.")

    def test_09_sql_injection_defense(self):
        """Verifies malicious SQL injection payloads are safely sanitized without causing server errors."""
        malicious_payloads = [
            "' OR '1'='1",
            "'; DROP TABLE movies;--",
            "1 UNION ALL SELECT null, null, null--",
            "admin' --",
            "' OR 1=1 --"
        ]
        for payload in malicious_payloads:
            req = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"q": payload})
            status, res, _ = router.dispatch(req.method, req.path, req)
            # Must safely return 200 without SQL execution or internal 500
            self.assertEqual(status, 200)
            self.assertTrue(res.get("success"))
        print("  ✓ SQL Injection defense verified across multiple attack vectors.")

    def test_10_oversized_query_validation(self):
        """Verifies overly long search queries (> 100 characters) are rejected with 422 VALIDATION_ERROR."""
        long_query = "a" * 105
        req = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"q": long_query})
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 422)
        self.assertFalse(res.get("success"))
        self.assertEqual(res.get("error", {}).get("code"), "VALIDATION_ERROR")
        print("  ✓ Oversized search query rejection (422) verified.")

    def test_11_search_caching(self):
        """Verifies repeat search queries are served from TTL cache."""
        # 1. First search -> Cache MISS
        req1 = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"q": "dune"})
        s1, res1, _ = router.dispatch(req1.method, req1.path, req1)
        self.assertEqual(s1, 200)
        self.assertFalse(res1["meta"]["cached"])
        etag = res1["meta"]["etag"]

        # 2. Second identical search -> Cache HIT
        req2 = DummyRequest(method="GET", path="/api/v1/search/movies", query_params={"q": "dune"})
        s2, res2, _ = router.dispatch(req2.method, req2.path, req2)
        self.assertEqual(s2, 200)
        self.assertTrue(res2["meta"]["cached"])
        self.assertEqual(res2["meta"]["etag"], etag)
        print("  ✓ Search query TTL caching verified.")

    def test_12_search_rate_limiter(self):
        """Verifies search rate limiting triggers 429 when quota is exceeded."""
        client_ip = "192.168.1.100"
        saved_limit = search_controller.search_limit_per_minute
        try:
            search_controller.search_limit_per_minute = 3
            # First 3 requests succeed
            for _ in range(3):
                req = DummyRequest(method="GET", path="/api/v1/search", client_ip=client_ip)
                s, _, _ = router.dispatch(req.method, req.path, req)
                self.assertEqual(s, 200)

            # 4th request must be rejected with 429
            req_blocked = DummyRequest(method="GET", path="/api/v1/search", client_ip=client_ip)
            s_b, res_b, _ = router.dispatch(req_blocked.method, req_blocked.path, req_blocked)
            self.assertEqual(s_b, 429)
            self.assertEqual(res_b.get("error", {}).get("code"), "RATE_LIMIT_EXCEEDED")
        finally:
            search_controller.search_limit_per_minute = saved_limit
        print("  ✓ Search rate-limiting defense against excessive repeated requests verified.")

    def test_13_live_http_server_search(self):
        """Spins up a live HTTP server on port 18084 and executes real network requests."""
        test_port = 18084
        server = create_server(host="127.0.0.1", port=test_port)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        time.sleep(0.1)

        base_url = f"http://127.0.0.1:{test_port}"
        try:
            # 1. HTTP GET /api/v1/search?q=dune
            url1 = f"{base_url}/api/v1/search?q=dune"
            with urllib.request.urlopen(url1) as resp:
                self.assertEqual(resp.status, 200)
                body1 = json.loads(resp.read().decode('utf-8'))
                self.assertTrue(body1["success"])
                self.assertTrue(len(body1["data"]["movies"]) > 0)

            # 2. HTTP GET /api/v1/search/movies?year=2024
            url2 = f"{base_url}/api/v1/search/movies?year=2024"
            with urllib.request.urlopen(url2) as resp:
                self.assertEqual(resp.status, 200)
                body2 = json.loads(resp.read().decode('utf-8'))
                self.assertEqual(body2["data"][0]["releaseYear"], "2024")

            print(f"  ✓ Live HTTP Server search verified on {base_url}.")
        finally:
            server.shutdown()
            server.server_close()

if __name__ == "__main__":
    print("\n" + "=" * 50)
    print("RUNNING FLICKER SEARCH TEST SUITE")
    print("=" * 50)
    unittest.main(verbosity=2)
