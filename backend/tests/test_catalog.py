#!/usr/bin/env python3
"""
Movie Catalog Automated Test Suite for Flicker Backend
Verifies all requirements from AGENTS.md & User prompt:
1. Movie listing & Pagination (page, limit, totalItems, totalPages)
2. Sorting (popularity, rating, release_year, title, asc/desc)
3. Filtering (genre_id, type, release_year, is_featured, is_coming_soon, min_rating)
4. Movie details with nested relations (genres, cast, directors, seasons)
5. Curated sections (trending, featured, top-rated, new-releases, coming-soon)
6. Similar movies recommendation based on genre overlap
7. Genres catalog and movies by genre
8. People listing, person details, and filmography (acting & directing credits)
9. Seasons and Episodes endpoints
10. Validation errors (422 VALIDATION_ERROR) and Not Found handling (404 NOT_FOUND)
11. Live HTTP Server end-to-end integration test on port 18082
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

class TestCatalogSuite(unittest.TestCase):
    def setUp(self):
        movie_repository.reset_for_tests()

    def test_01_movies_pagination(self):
        """Verifies movie listing respects pagination parameters (page, limit) and returns accurate meta."""
        req1 = DummyRequest(method="GET", path="/api/v1/movies", query_params={"page": "1", "limit": "3"})
        status1, res1, _ = router.dispatch(req1.method, req1.path, req1)

        self.assertEqual(status1, 200)
        self.assertTrue(res1.get("success"))
        data1 = res1.get("data", [])
        meta1 = res1.get("meta", {})

        self.assertEqual(len(data1), 3)
        self.assertEqual(meta1.get("page"), 1)
        self.assertEqual(meta1.get("limit"), 3)
        self.assertEqual(meta1.get("totalItems"), 10)
        self.assertEqual(meta1.get("totalPages"), 4)

        # Page 2
        req2 = DummyRequest(method="GET", path="/api/v1/movies", query_params={"page": "2", "limit": "3"})
        status2, res2, _ = router.dispatch(req2.method, req2.path, req2)
        self.assertEqual(status2, 200)
        data2 = res2.get("data", [])
        self.assertEqual(len(data2), 3)
        # Ensure page 1 and page 2 return distinct movies
        ids1 = {m["id"] for m in data1}
        ids2 = {m["id"] for m in data2}
        self.assertTrue(ids1.isdisjoint(ids2))
        print("  ✓ Movie listing pagination and meta verified.")

    def test_02_movies_sorting(self):
        """Verifies movie sorting by rating, release_year, and popularity in asc/desc order."""
        # 1. Sort by rating:desc
        req_rating = DummyRequest(method="GET", path="/api/v1/movies", query_params={"sort": "rating:desc"})
        _, res_rating, _ = router.dispatch(req_rating.method, req_rating.path, req_rating)
        movies_r = res_rating["data"]
        ratings = [m["rating"] for m in movies_r]
        self.assertEqual(ratings, sorted(ratings, reverse=True))

        # 2. Sort by release_year:asc
        req_year = DummyRequest(method="GET", path="/api/v1/movies", query_params={"sort": "release_year:asc"})
        _, res_year, _ = router.dispatch(req_year.method, req_year.path, req_year)
        movies_y = res_year["data"]
        self.assertEqual(movies_y[0]["releaseYear"], "2001")  # Spirited Away

        # 3. Sort by popularity:desc (default)
        req_pop = DummyRequest(method="GET", path="/api/v1/movies")
        _, res_pop, _ = router.dispatch(req_pop.method, req_pop.path, req_pop)
        self.assertEqual(res_pop["data"][0]["id"], "m_dune2")  # Dune 2 highest score
        print("  ✓ Movie catalog sorting mechanisms verified.")

    def test_03_movies_filtering(self):
        """Verifies filtering movies by genre_id, content type, release_year, min_rating, and is_coming_soon."""
        # 1. Filter by Genre (Sci-Fi: 878)
        req_genre = DummyRequest(method="GET", path="/api/v1/movies", query_params={"genre_id": "878"})
        _, res_g, _ = router.dispatch(req_genre.method, req_genre.path, req_genre)
        for m in res_g["data"]:
            genre_ids = [g["id"] for g in m.get("genres", [])]
            self.assertIn(878, genre_ids)

        # 2. Filter by Type (Series)
        req_type = DummyRequest(method="GET", path="/api/v1/movies", query_params={"type": "series"})
        _, res_t, _ = router.dispatch(req_type.method, req_type.path, req_type)
        self.assertEqual(len(res_t["data"]), 1)
        self.assertEqual(res_t["data"][0]["id"], "s_arcane")

        # 3. Filter by Release Year
        req_year = DummyRequest(method="GET", path="/api/v1/movies", query_params={"release_year": "2024"})
        _, res_y, _ = router.dispatch(req_year.method, req_year.path, req_year)
        self.assertEqual(len(res_y["data"]), 1)
        self.assertEqual(res_y["data"][0]["id"], "m_dune2")

        # 4. Filter by Minimum Rating >= 8.9
        req_rating = DummyRequest(method="GET", path="/api/v1/movies", query_params={"min_rating": "8.9"})
        _, res_r, _ = router.dispatch(req_rating.method, req_rating.path, req_rating)
        for m in res_r["data"]:
            self.assertGreaterEqual(m["rating"], 8.9)

        # 5. Filter by Coming Soon
        req_coming = DummyRequest(method="GET", path="/api/v1/movies", query_params={"is_coming_soon": "true"})
        _, res_c, _ = router.dispatch(req_coming.method, req_coming.path, req_coming)
        self.assertEqual(len(res_c["data"]), 1)
        self.assertEqual(res_c["data"][0]["id"], "m_mickey17")
        print("  ✓ Multi-dimensional movie catalog filtering verified.")

    def test_04_movie_detail_and_relations(self):
        """Verifies movie detail includes nested genres, cast members, directors, and seasons."""
        # 1. Movie detail with relations
        req_detail = DummyRequest(method="GET", path="/api/v1/movies/m_dune2")
        status_d, res_d, _ = router.dispatch(req_detail.method, req_detail.path, req_detail)

        self.assertEqual(status_d, 200)
        movie = res_d.get("data", {})
        self.assertEqual(movie["title"], "Dune: Part Two")
        self.assertEqual(movie["runtimeMinutes"], 166)
        
        # Verify genres
        genre_names = [g["name"] for g in movie.get("genres", [])]
        self.assertIn("Sci-Fi", genre_names)
        self.assertIn("Adventure", genre_names)

        # Verify cast
        cast_names = [c["name"] for c in movie.get("cast", [])]
        self.assertIn("Timothée Chalamet", cast_names)
        self.assertIn("Zendaya", cast_names)

        # Verify directors
        dir_names = [d["name"] for d in movie.get("directors", [])]
        self.assertIn("Denis Villeneuve", dir_names)

        # 2. Sub-resource: /cast
        req_cast = DummyRequest(method="GET", path="/api/v1/movies/m_dune2/cast")
        status_c, res_c, _ = router.dispatch(req_cast.method, req_cast.path, req_cast)
        self.assertEqual(status_c, 200)
        self.assertGreaterEqual(len(res_c["data"]), 3)

        # 3. Sub-resource: /directors
        req_dir = DummyRequest(method="GET", path="/api/v1/movies/m_dune2/directors")
        status_dir, res_dir, _ = router.dispatch(req_dir.method, req_dir.path, req_dir)
        self.assertEqual(status_dir, 200)
        self.assertEqual(res_dir["data"][0]["name"], "Denis Villeneuve")

        # 4. Sub-resource: /seasons on series
        req_seasons = DummyRequest(method="GET", path="/api/v1/movies/s_arcane/seasons")
        status_s, res_s, _ = router.dispatch(req_seasons.method, req_seasons.path, req_seasons)
        self.assertEqual(status_s, 200)
        self.assertEqual(len(res_s["data"]), 2)
        print("  ✓ Movie detail and relational sub-resources verified.")

    def test_05_curated_movie_sections(self):
        """Verifies curated endpoints: trending, featured, top-rated, new-releases, coming-soon."""
        # 1. Trending
        req_tr = DummyRequest(method="GET", path="/api/v1/movies/trending")
        s_tr, res_tr, _ = router.dispatch(req_tr.method, req_tr.path, req_tr)
        self.assertEqual(s_tr, 200)
        self.assertTrue(len(res_tr["data"]) > 0)

        # 2. Featured
        req_feat = DummyRequest(method="GET", path="/api/v1/movies/featured")
        s_f, res_f, _ = router.dispatch(req_feat.method, req_feat.path, req_feat)
        self.assertEqual(s_f, 200)
        self.assertTrue(res_f["data"]["isFeatured"])

        # 3. Top Rated
        req_top = DummyRequest(method="GET", path="/api/v1/movies/top-rated")
        s_top, res_top, _ = router.dispatch(req_top.method, req_top.path, req_top)
        self.assertEqual(s_top, 200)
        self.assertEqual(res_top["data"][0]["rating"], 9.0)

        # 4. New Releases
        req_new = DummyRequest(method="GET", path="/api/v1/movies/new-releases")
        s_new, res_new, _ = router.dispatch(req_new.method, req_new.path, req_new)
        self.assertEqual(s_new, 200)
        self.assertEqual(res_new["data"][0]["releaseYear"], "2025")

        # 5. Coming Soon
        req_cs = DummyRequest(method="GET", path="/api/v1/movies/coming-soon")
        s_cs, res_cs, _ = router.dispatch(req_cs.method, req_cs.path, req_cs)
        self.assertEqual(s_cs, 200)
        self.assertTrue(res_cs["data"][0]["isComingSoon"])
        print("  ✓ Curated movie sections (trending, featured, top-rated, new-releases, coming-soon) verified.")

    def test_06_similar_movies(self):
        """Verifies similar movies recommendation based on genre overlap."""
        req_sim = DummyRequest(method="GET", path="/api/v1/movies/m_dune2/similar", query_params={"limit": "4"})
        status, res, _ = router.dispatch(req_sim.method, req_sim.path, req_sim)

        self.assertEqual(status, 200)
        similar = res.get("data", [])
        self.assertTrue(len(similar) > 0)
        # Ensure the target movie itself is excluded
        similar_ids = [m["id"] for m in similar]
        self.assertNotIn("m_dune2", similar_ids)
        print("  ✓ Similar movies content-based recommendation verified.")

    def test_07_genres_catalog(self):
        """Verifies listing all genres, individual genre details, and movies belonging to a genre."""
        # 1. List all genres
        req_g = DummyRequest(method="GET", path="/api/v1/genres")
        s_g, res_g, _ = router.dispatch(req_g.method, req_g.path, req_g)
        self.assertEqual(s_g, 200)
        self.assertEqual(len(res_g["data"]), 8)

        # 2. Get genre detail (Sci-Fi: 878)
        req_detail = DummyRequest(method="GET", path="/api/v1/genres/878")
        s_d, res_d, _ = router.dispatch(req_detail.method, req_detail.path, req_detail)
        self.assertEqual(s_d, 200)
        self.assertEqual(res_d["data"]["name"], "Sci-Fi")
        self.assertEqual(res_d["data"]["slug"], "sci-fi")

        # 3. Get movies by genre
        req_gm = DummyRequest(method="GET", path="/api/v1/genres/878/movies", query_params={"limit": "5"})
        s_gm, res_gm, _ = router.dispatch(req_gm.method, req_gm.path, req_gm)
        self.assertEqual(s_gm, 200)
        self.assertTrue(len(res_gm["data"]) > 0)
        self.assertEqual(res_gm["meta"]["limit"], 5)
        print("  ✓ Genres catalog and genre movie discovery verified.")

    def test_08_people_and_credits(self):
        """Verifies people listing, person detail, and filmography (acted in & directed)."""
        # 1. List people with pagination
        req_p = DummyRequest(method="GET", path="/api/v1/people", query_params={"page": "1", "limit": "5"})
        s_p, res_p, _ = router.dispatch(req_p.method, req_p.path, req_p)
        self.assertEqual(s_p, 200)
        self.assertEqual(len(res_p["data"]), 5)
        self.assertEqual(res_p["meta"]["totalItems"], 19)

        # 2. Person detail: Christopher Nolan (d1)
        req_nolan = DummyRequest(method="GET", path="/api/v1/people/d1")
        s_nolan, res_nolan, _ = router.dispatch(req_nolan.method, req_nolan.path, req_nolan)
        self.assertEqual(s_nolan, 200)
        nolan_data = res_nolan["data"]
        self.assertEqual(nolan_data["name"], "Christopher Nolan")
        self.assertIn("filmography", nolan_data)
        directed_titles = [m["title"] for m in nolan_data["filmography"]["asDirector"]]
        self.assertIn("Oppenheimer", directed_titles)
        self.assertIn("Interstellar", directed_titles)
        self.assertIn("The Dark Knight", directed_titles)

        # 3. Person movies sub-resource
        req_pm = DummyRequest(method="GET", path="/api/v1/people/d1/movies")
        s_pm, res_pm, _ = router.dispatch(req_pm.method, req_pm.path, req_pm)
        self.assertEqual(s_pm, 200)
        self.assertTrue(len(res_pm["data"]["asDirector"]) >= 4)
        print("  ✓ People catalog and filmography cross-referencing verified.")

    def test_09_seasons_and_episodes(self):
        """Verifies Season detail with episode list and individual Episode detail."""
        # 1. Season detail
        req_s = DummyRequest(method="GET", path="/api/v1/seasons/season_arcane_1")
        s_s, res_s, _ = router.dispatch(req_s.method, req_s.path, req_s)
        self.assertEqual(s_s, 200)
        self.assertEqual(res_s["data"]["title"], "Season 1")
        self.assertEqual(res_s["data"]["episodeCount"], 3)

        # 2. Season episodes sub-resource
        req_se = DummyRequest(method="GET", path="/api/v1/seasons/season_arcane_1/episodes")
        s_se, res_se, _ = router.dispatch(req_se.method, req_se.path, req_se)
        self.assertEqual(s_se, 200)
        self.assertEqual(len(res_se["data"]), 3)
        self.assertEqual(res_se["data"][0]["title"], "Welcome to the Playground")

        # 3. Individual episode detail
        req_ep = DummyRequest(method="GET", path="/api/v1/episodes/ep_arcane_s1_1")
        s_ep, res_ep, _ = router.dispatch(req_ep.method, req_ep.path, req_ep)
        self.assertEqual(s_ep, 200)
        self.assertEqual(res_ep["data"]["title"], "Welcome to the Playground")
        self.assertEqual(res_ep["data"]["runtimeMinutes"], 42)
        print("  ✓ Television Seasons and Episodes endpoints verified.")

    def test_10_validation_and_not_found_errors(self):
        """Verifies 422 VALIDATION_ERROR on malformed parameters and 404 NOT_FOUND on unknown resources."""
        # 1. Invalid pagination page
        req_bad_p = DummyRequest(method="GET", path="/api/v1/movies", query_params={"page": "0"})
        s_bp, res_bp, _ = router.dispatch(req_bad_p.method, req_bad_p.path, req_bad_p)
        self.assertEqual(s_bp, 422)
        self.assertEqual(res_bp.get("error", {}).get("code"), "VALIDATION_ERROR")

        # 2. Invalid limit (> 100)
        req_bad_lim = DummyRequest(method="GET", path="/api/v1/movies", query_params={"limit": "150"})
        s_bl, res_bl, _ = router.dispatch(req_bad_lim.method, req_bad_lim.path, req_bad_lim)
        self.assertEqual(s_bl, 422)

        # 3. Invalid sort field
        req_bad_s = DummyRequest(method="GET", path="/api/v1/movies", query_params={"sort": "invalid_column"})
        s_bs, res_bs, _ = router.dispatch(req_bad_s.method, req_bad_s.path, req_bad_s)
        self.assertEqual(s_bs, 422)

        # 4. 404 for unknown movie ID
        req_404_m = DummyRequest(method="GET", path="/api/v1/movies/unknown_movie_xyz")
        s_404m, res_404m, _ = router.dispatch(req_404_m.method, req_404_m.path, req_404_m)
        self.assertEqual(s_404m, 404)
        self.assertEqual(res_404m.get("error", {}).get("code"), "MOVIE_NOT_FOUND")

        # 5. 404 for unknown genre ID
        req_404_g = DummyRequest(method="GET", path="/api/v1/genres/999999")
        s_404g, res_404g, _ = router.dispatch(req_404_g.method, req_404_g.path, req_404_g)
        self.assertEqual(s_404g, 404)
        self.assertEqual(res_404g.get("error", {}).get("code"), "GENRE_NOT_FOUND")

        # 6. 404 for unknown person ID
        req_404_p = DummyRequest(method="GET", path="/api/v1/people/unknown_person_abc")
        s_404p, res_404p, _ = router.dispatch(req_404_p.method, req_404_p.path, req_404_p)
        self.assertEqual(s_404p, 404)
        self.assertEqual(res_404p.get("error", {}).get("code"), "PERSON_NOT_FOUND")

        # 7. 404 for unknown season ID
        req_404_s = DummyRequest(method="GET", path="/api/v1/seasons/unknown_season_123")
        s_404s, res_404s, _ = router.dispatch(req_404_s.method, req_404_s.path, req_404_s)
        self.assertEqual(s_404s, 404)
        self.assertEqual(res_404s.get("error", {}).get("code"), "SEASON_NOT_FOUND")

        # 8. 404 for unknown episode ID
        req_404_e = DummyRequest(method="GET", path="/api/v1/episodes/unknown_episode_456")
        s_404e, res_404e, _ = router.dispatch(req_404_e.method, req_404_e.path, req_404_e)
        self.assertEqual(s_404e, 404)
        self.assertEqual(res_404e.get("error", {}).get("code"), "EPISODE_NOT_FOUND")
        print("  ✓ Validation error (422) and resource not found (404) handling verified.")

    def test_11_live_http_server_catalog(self):
        """Spins up a live HTTP server on port 18082 and executes real HTTP network requests against catalog APIs."""
        test_port = 18082
        server = create_server(host="127.0.0.1", port=test_port)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        time.sleep(0.1)

        base_url = f"http://127.0.0.1:{test_port}"
        try:
            # 1. HTTP GET /api/v1/movies?limit=2
            url1 = f"{base_url}/api/v1/movies?limit=2"
            with urllib.request.urlopen(url1) as resp:
                self.assertEqual(resp.status, 200)
                body1 = json.loads(resp.read().decode('utf-8'))
                self.assertEqual(len(body1["data"]), 2)
                self.assertEqual(body1["meta"]["limit"], 2)

            # 2. HTTP GET /api/v1/movies/m_dune2
            url2 = f"{base_url}/api/v1/movies/m_dune2"
            with urllib.request.urlopen(url2) as resp:
                self.assertEqual(resp.status, 200)
                body2 = json.loads(resp.read().decode('utf-8'))
                self.assertEqual(body2["data"]["title"], "Dune: Part Two")

            # 3. HTTP GET /api/v1/genres
            url3 = f"{base_url}/api/v1/genres"
            with urllib.request.urlopen(url3) as resp:
                self.assertEqual(resp.status, 200)
                body3 = json.loads(resp.read().decode('utf-8'))
                self.assertEqual(len(body3["data"]), 8)

            # 4. HTTP GET /api/v1/people/d1
            url4 = f"{base_url}/api/v1/people/d1"
            with urllib.request.urlopen(url4) as resp:
                self.assertEqual(resp.status, 200)
                body4 = json.loads(resp.read().decode('utf-8'))
                self.assertEqual(body4["data"]["name"], "Christopher Nolan")

            print(f"  ✓ Live HTTP Server catalog integration verified on {base_url}.")
        finally:
            server.shutdown()
            server.server_close()

if __name__ == "__main__":
    print("\n" + "=" * 50)
    print("RUNNING FLICKER MOVIE CATALOG TEST SUITE")
    print("=" * 50)
    unittest.main(verbosity=2)
