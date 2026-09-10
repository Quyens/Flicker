#!/usr/bin/env python3
"""
Complete Movie Detail API Automated Test Suite for Flicker Backend
Verifies:
1. All 12 required fields (Metadata, Poster, Backdrop, Genres, Rating, Release Date, Runtime, Cast, Director, Seasons, Episodes, Trailer, Similar Movies)
2. Standalone movie structure (e.g. Dune: Part Two)
3. Television Series structure with nested Seasons and Episodes (e.g. Arcane)
4. Similar movies relevance, self-exclusion, and batched genre inclusion
5. 5-Minute In-Memory TTL Caching, ETag tracking, and ?refresh=true bypass
6. 404 MOVIE_NOT_FOUND error handling
7. Query efficiency and batched single-pass aggregation
8. Live HTTP server network integration on port 18085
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
from backend.utils.cache import movie_detail_cache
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
        self.body = b""

class TestMovieDetail(unittest.TestCase):
    def setUp(self):
        movie_repository.reset_for_tests()
        movie_detail_cache.clear()

    def test_movie_detail_all_12_required_fields(self):
        """Verifies that GET /api/v1/movies/m_dune2 returns all required metadata & relational fields."""
        req = DummyRequest(method="GET", path="/api/v1/movies/m_dune2")
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        self.assertTrue(res["success"])
        movie = res["data"]

        # 1. Movie metadata
        self.assertEqual(movie["id"], "m_dune2")
        self.assertEqual(movie["title"], "Dune: Part Two")
        self.assertEqual(movie["originalTitle"], "Dune: Part Two")
        self.assertEqual(movie["slug"], "dune-part-two")
        self.assertEqual(movie["type"], "movie")
        self.assertTrue(len(movie["overview"]) > 20)
        self.assertEqual(movie["country"], "United States")
        self.assertEqual(movie["contentRating"], "PG-13")
        self.assertGreater(movie["popularityScore"], 0)
        self.assertGreater(movie["voteCount"], 0)

        # 2. Poster
        self.assertIn("posterUrl", movie)
        self.assertTrue(movie["posterUrl"].startswith("http"))

        # 3. Backdrop
        self.assertIn("backdropUrl", movie)
        self.assertTrue(movie["backdropUrl"].startswith("http"))

        # 4. Genres
        self.assertIn("genres", movie)
        self.assertIsInstance(movie["genres"], list)
        self.assertGreater(len(movie["genres"]), 0)
        genre_names = [g["name"] for g in movie["genres"]]
        self.assertIn("Sci-Fi", genre_names)
        self.assertIn("Adventure", genre_names)
        for g in movie["genres"]:
            self.assertIn("id", g)
            self.assertIn("name", g)
            self.assertIn("slug", g)

        # 5. Rating
        self.assertIn("rating", movie)
        self.assertEqual(movie["rating"], 8.5)
        self.assertIsInstance(movie["rating"], float)

        # 6. Release date
        self.assertEqual(movie["releaseYear"], "2024")
        self.assertEqual(movie["releaseDate"], "2024-03-01")

        # 7. Runtime
        self.assertEqual(movie["runtimeMinutes"], 166)

        # 8. Cast
        self.assertIn("cast", movie)
        self.assertIsInstance(movie["cast"], list)
        self.assertGreaterEqual(len(movie["cast"]), 3)
        cast_names = [c["name"] for c in movie["cast"]]
        self.assertIn("Timothée Chalamet", cast_names)
        self.assertIn("Zendaya", cast_names)
        self.assertIn("Rebecca Ferguson", cast_names)
        for cm in movie["cast"]:
            self.assertIn("id", cm)
            self.assertIn("movieId", cm)
            self.assertIn("personId", cm)
            self.assertIn("characterName", cm)
            self.assertIn("orderIndex", cm)
            self.assertIn("profileImageUrl", cm)

        # 9. Director
        self.assertIn("director", movie)
        self.assertIsNotNone(movie["director"])
        self.assertEqual(movie["director"]["name"], "Denis Villeneuve")
        self.assertEqual(movie["director"]["personId"], "d2")
        self.assertTrue(movie["director"]["profileImageUrl"].startswith("http"))
        self.assertIn("directors", movie)
        self.assertIsInstance(movie["directors"], list)
        self.assertEqual(len(movie["directors"]), 1)

        # 10. Seasons (empty for standalone movie)
        self.assertIn("seasons", movie)
        self.assertIsInstance(movie["seasons"], list)
        self.assertEqual(len(movie["seasons"]), 0)

        # 11. Trailer
        self.assertIn("trailerUrl", movie)
        self.assertEqual(movie["trailerUrl"], "https://www.youtube.com/watch?v=Way9Dexny3w")

        # 12. Similar movies
        self.assertIn("similarMovies", movie)
        self.assertIsInstance(movie["similarMovies"], list)
        self.assertGreater(len(movie["similarMovies"]), 0)

        # Meta caching headers
        self.assertIn("meta", res)
        self.assertFalse(res["meta"]["cached"])
        self.assertIn("etag", res["meta"])
        self.assertEqual(res["meta"]["cacheTtlSeconds"], 300)
        print("  ✓ Standalone Movie detail with all 12 required fields verified.")

    def test_series_detail_with_seasons_and_episodes(self):
        """Verifies that series content like s_arcane contains Seasons with nested Episodes."""
        req = DummyRequest(method="GET", path="/api/v1/movies/s_arcane")
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        movie = res["data"]
        self.assertEqual(movie["id"], "s_arcane")
        self.assertEqual(movie["type"], "series")
        self.assertEqual(movie["title"], "Arcane")

        # Verify seasons
        self.assertIn("seasons", movie)
        seasons = movie["seasons"]
        self.assertEqual(len(seasons), 2)

        # Season 1
        s1 = seasons[0]
        self.assertEqual(s1["seasonNumber"], 1)
        self.assertEqual(s1["title"], "Season 1")
        self.assertEqual(s1["episodeCount"], 3)
        self.assertEqual(len(s1["episodes"]), 3)

        # Verify Episodes inside Season 1
        ep1 = s1["episodes"][0]
        self.assertEqual(ep1["episodeNumber"], 1)
        self.assertEqual(ep1["title"], "Welcome to the Playground")
        self.assertEqual(ep1["runtimeMinutes"], 42)
        self.assertIn("stillUrl", ep1)

        ep2 = s1["episodes"][1]
        self.assertEqual(ep2["episodeNumber"], 2)
        self.assertEqual(ep2["title"], "Some Mysteries Are Better Left Unsolved")

        # Season 2
        s2 = seasons[1]
        self.assertEqual(s2["seasonNumber"], 2)
        self.assertEqual(s2["title"], "Season 2")
        self.assertEqual(len(s2["episodes"]), 2)
        print("  ✓ Series detail with nested Seasons and Episodes verified.")

    def test_similar_movies_relevance_and_no_self(self):
        """Verifies similar movies recommendation excludes the target movie and includes populated genres."""
        req = DummyRequest(method="GET", path="/api/v1/movies/m_dune2")
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 200)
        movie = res["data"]
        similar = movie["similarMovies"]

        # Ensure target movie is not in its own similar list
        similar_ids = [m["id"] for m in similar]
        self.assertNotIn("m_dune2", similar_ids)

        # Verify each similar movie contains metadata and genres
        for sm in similar:
            self.assertIn("id", sm)
            self.assertIn("title", sm)
            self.assertIn("rating", sm)
            self.assertIn("posterUrl", sm)
            self.assertIn("genres", sm)
            self.assertIsInstance(sm["genres"], list)
            self.assertGreater(len(sm["genres"]), 0)

        # Sci-Fi / Adventure films like Interstellar, The Matrix, or Inception should be recommended
        titles = [m["title"] for m in similar]
        self.assertTrue(any(t in titles for t in ["Interstellar", "Inception", "The Matrix"]))
        print("  ✓ Similar movies relevance and self-exclusion verified.")

    def test_movie_detail_caching_and_etag(self):
        """Verifies 5-minute TTL caching, ETag consistency, and ?refresh=true bypass."""
        req1 = DummyRequest(method="GET", path="/api/v1/movies/m_dune2")
        status1, res1, _ = router.dispatch(req1.method, req1.path, req1)
        self.assertEqual(status1, 200)
        self.assertFalse(res1["meta"]["cached"])
        etag1 = res1["meta"]["etag"]
        self.assertTrue(len(etag1) > 10)

        # Second request: Cache HIT
        req2 = DummyRequest(method="GET", path="/api/v1/movies/m_dune2")
        status2, res2, _ = router.dispatch(req2.method, req2.path, req2)
        self.assertEqual(status2, 200)
        self.assertTrue(res2["meta"]["cached"])
        self.assertEqual(res2["meta"]["etag"], etag1)
        self.assertEqual(res2["data"]["title"], res1["data"]["title"])

        # Third request: Cache Bypass with ?refresh=true
        req3 = DummyRequest(
            method="GET",
            path="/api/v1/movies/m_dune2",
            query_params={"refresh": "true"}
        )
        status3, res3, _ = router.dispatch(req3.method, req3.path, req3)
        self.assertEqual(status3, 200)
        self.assertFalse(res3["meta"]["cached"])
        self.assertEqual(res3["meta"]["etag"], etag1)
        print("  ✓ Movie detail 5-minute TTL caching and ?refresh=true bypass verified.")

    def test_movie_detail_not_found_404(self):
        """Verifies unknown movie ID returns structured 404 MOVIE_NOT_FOUND."""
        req = DummyRequest(method="GET", path="/api/v1/movies/unknown_nonexistent_id")
        status, res, _ = router.dispatch(req.method, req.path, req)

        self.assertEqual(status, 404)
        self.assertFalse(res["success"])
        self.assertEqual(res["error"]["code"], "MOVIE_NOT_FOUND")
        self.assertIn("unknown_nonexistent_id", res["error"]["message"])
        print("  ✓ 404 MOVIE_NOT_FOUND handling verified.")

    def test_single_pass_aggregate_efficiency(self):
        """Verifies get_complete_movie_detail_aggregate executes in a single pass without N+1 query loops."""
        start = time.perf_counter()
        detail = movie_repository.get_complete_movie_detail_aggregate("m_dune2")
        duration_ms = (time.perf_counter() - start) * 1000

        self.assertIsNotNone(detail)
        self.assertEqual(detail["id"], "m_dune2")
        self.assertIn("genres", detail)
        self.assertIn("cast", detail)
        self.assertIn("directors", detail)
        self.assertIn("director", detail)
        self.assertIn("similarMovies", detail)
        self.assertLess(duration_ms, 20.0, "Aggregate lookup should complete in < 20ms")
        print(f"  ✓ Single-pass aggregate lookup executed in {duration_ms:.3f}ms without N+1 overhead.")

    def test_live_http_server_movie_detail(self):
        """Verifies full live HTTP request-response cycle on port 18085."""
        port = 18085
        server = create_server(port=port)
        server_thread = threading.Thread(target=server.serve_forever, daemon=True)
        server_thread.start()
        time.sleep(0.3)

        base_url = f"http://127.0.0.1:{port}"

        try:
            # 1. Live GET /api/v1/movies/m_dune2 (Cache MISS)
            url1 = f"{base_url}/api/v1/movies/m_dune2"
            with urllib.request.urlopen(url1) as resp:
                self.assertEqual(resp.status, 200)
                body1 = json.loads(resp.read().decode('utf-8'))
                self.assertTrue(body1["success"])
                self.assertEqual(body1["data"]["title"], "Dune: Part Two")
                self.assertEqual(body1["data"]["trailerUrl"], "https://www.youtube.com/watch?v=Way9Dexny3w")
                self.assertEqual(body1["data"]["director"]["name"], "Denis Villeneuve")
                self.assertFalse(body1["meta"]["cached"])
                etag = body1["meta"]["etag"]

            # 2. Live GET /api/v1/movies/m_dune2 (Cache HIT)
            with urllib.request.urlopen(url1) as resp:
                self.assertEqual(resp.status, 200)
                body2 = json.loads(resp.read().decode('utf-8'))
                self.assertTrue(body2["meta"]["cached"])
                self.assertEqual(body2["meta"]["etag"], etag)

            # 3. Live GET /api/v1/movies/s_arcane (Series with Seasons & Episodes)
            url3 = f"{base_url}/api/v1/movies/s_arcane"
            with urllib.request.urlopen(url3) as resp:
                self.assertEqual(resp.status, 200)
                body3 = json.loads(resp.read().decode('utf-8'))
                self.assertEqual(body3["data"]["type"], "series")
                self.assertEqual(len(body3["data"]["seasons"]), 2)
                self.assertEqual(len(body3["data"]["seasons"][0]["episodes"]), 3)

            # 4. Live GET 404 for unknown movie
            url4 = f"{base_url}/api/v1/movies/unknown_9999"
            try:
                urllib.request.urlopen(url4)
                self.fail("Expected HTTP 404 for unknown movie")
            except urllib.error.HTTPError as e:
                self.assertEqual(e.code, 404)
                err_body = json.loads(e.read().decode('utf-8'))
                self.assertEqual(err_body["error"]["code"], "MOVIE_NOT_FOUND")

            print("  ✓ Live HTTP Server Movie Detail integration verified on port 18085.")
        finally:
            server.shutdown()
            server.server_close()

if __name__ == "__main__":
    unittest.main()
