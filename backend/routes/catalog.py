"""
Movie Catalog Route Registration
Registers public API endpoints for Movies, Genres, People, Cast, Directors, Seasons, and Episodes.
"""

from typing import Any
from ..controllers.catalog_controller import catalog_controller

def register_catalog_routes(router: Any):
    """
    Registers catalog endpoints on the central Router.
    Static paths are registered prior to dynamic {id} parameterized paths to ensure proper dispatching.
    """

    # --- Movies Curated & Static Sections ---
    router.add_route("GET", "/api/v1/movies/trending", catalog_controller.get_trending, is_public=True)
    router.add_route("GET", "/api/v1/movies/featured", catalog_controller.get_featured, is_public=True)
    router.add_route("GET", "/api/v1/movies/top-rated", catalog_controller.get_top_rated, is_public=True)
    router.add_route("GET", "/api/v1/movies/new-releases", catalog_controller.get_new_releases, is_public=True)
    router.add_route("GET", "/api/v1/movies/coming-soon", catalog_controller.get_coming_soon, is_public=True)

    # --- Movies Sub-resources ---
    router.add_route("GET", "/api/v1/movies/{id}/similar", catalog_controller.get_similar, is_public=True)
    router.add_route("GET", "/api/v1/movies/{id}/cast", catalog_controller.get_movie_cast, is_public=True)
    router.add_route("GET", "/api/v1/movies/{id}/directors", catalog_controller.get_movie_directors, is_public=True)
    router.add_route("GET", "/api/v1/movies/{id}/seasons", catalog_controller.get_movie_seasons, is_public=True)

    # --- Movie Detail & List ---
    router.add_route("GET", "/api/v1/movies/{id}", catalog_controller.get_movie, is_public=True)
    router.add_route("GET", "/api/v1/movies", catalog_controller.list_movies, is_public=True)

    # --- Genres ---
    router.add_route("GET", "/api/v1/genres/{id}/movies", catalog_controller.get_genre_movies, is_public=True)
    router.add_route("GET", "/api/v1/genres/{id}", catalog_controller.get_genre, is_public=True)
    router.add_route("GET", "/api/v1/genres", catalog_controller.list_genres, is_public=True)

    # --- People ---
    router.add_route("GET", "/api/v1/people/{id}/movies", catalog_controller.get_person_movies, is_public=True)
    router.add_route("GET", "/api/v1/people/{id}", catalog_controller.get_person, is_public=True)
    router.add_route("GET", "/api/v1/people", catalog_controller.list_people, is_public=True)

    # --- Seasons & Episodes ---
    router.add_route("GET", "/api/v1/seasons/{id}/episodes", catalog_controller.get_season_episodes, is_public=True)
    router.add_route("GET", "/api/v1/seasons/{id}", catalog_controller.get_season, is_public=True)
    router.add_route("GET", "/api/v1/episodes/{id}", catalog_controller.get_episode, is_public=True)
