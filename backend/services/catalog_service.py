"""
Movie Catalog Service
Encapsulates business logic for catalog queries, relationships, pagination calculation,
and error handling for Movies, Genres, People, Cast, Directors, Seasons, and Episodes.
"""

import math
from typing import Any, Dict, List, Optional, Tuple

from ..repositories.movie_repository import MovieRepository, movie_repository
from ..models.catalog import Movie, Genre, Person, Season, Episode
from ..utils.cache import TTLCache, movie_detail_cache
from ..utils.errors import NotFoundError
from .base import BaseService

class CatalogService(BaseService):
    def __init__(
        self,
        repo: Optional[MovieRepository] = None,
        cache: Optional[TTLCache] = None
    ):
        self.movie_repo = repo or movie_repository
        self.cache = cache or movie_detail_cache

    def _paginate_response(
        self,
        movies: List[Movie],
        total: int,
        page: int,
        limit: int
    ) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        total_pages = max(1, math.ceil(total / limit)) if limit > 0 else 1
        data = [
            m.to_dict(genres=self.movie_repo.get_movie_genres(m.id))
            for m in movies
        ]
        meta = {
            "page": page,
            "limit": limit,
            "totalItems": total,
            "totalPages": total_pages
        }
        return data, meta

    # --- Movies ---

    def list_movies(self, params: Dict[str, Any]) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        movies, total = self.movie_repo.list_movies(
            genre_id=params.get("genreId"),
            content_type=params.get("type"),
            release_year=params.get("releaseYear"),
            is_featured=params.get("isFeatured"),
            is_coming_soon=params.get("isComingSoon"),
            min_rating=params.get("minRating"),
            sort_by=params.get("sortBy", "popularity"),
            sort_order=params.get("sortOrder", "desc"),
            page=params.get("page", 1),
            limit=params.get("limit", 20)
        )
        return self._paginate_response(movies, total, params.get("page", 1), params.get("limit", 20))

    def get_movie_detail(
        self,
        movie_id: str,
        bypass_cache: bool = False
    ) -> Tuple[Dict[str, Any], str, bool]:
        """
        Retrieves complete movie detail aggregate with 5-minute TTL caching and ETag.
        Returns: (data_dict, etag, is_cache_hit)
        """
        cache_key = f"movie_detail_{movie_id}"
        if not bypass_cache:
            cached = self.cache.get(cache_key)
            if cached is not None:
                cached_data, etag, _ = cached
                return cached_data, etag, True

        detail = self.movie_repo.get_complete_movie_detail_aggregate(movie_id)
        if not detail:
            raise NotFoundError(f"Movie with ID '{movie_id}' not found", code="MOVIE_NOT_FOUND")

        etag = self.cache.set(cache_key, detail, ttl_seconds=300)
        return detail, etag, False


    def get_movie_cast(self, movie_id: str) -> List[Dict[str, Any]]:
        movie = self.movie_repo.find_movie_by_id(movie_id)
        if not movie:
            raise NotFoundError(f"Movie with ID '{movie_id}' not found", code="MOVIE_NOT_FOUND")

        cast = self.movie_repo.get_movie_cast(movie_id)
        return [c.to_dict() for c in cast]

    def get_movie_directors(self, movie_id: str) -> List[Dict[str, Any]]:
        movie = self.movie_repo.find_movie_by_id(movie_id)
        if not movie:
            raise NotFoundError(f"Movie with ID '{movie_id}' not found", code="MOVIE_NOT_FOUND")

        directors = self.movie_repo.get_movie_directors(movie_id)
        return [d.to_dict() for d in directors]

    def get_movie_seasons(self, movie_id: str) -> List[Dict[str, Any]]:
        movie = self.movie_repo.find_movie_by_id(movie_id)
        if not movie:
            raise NotFoundError(f"Movie with ID '{movie_id}' not found", code="MOVIE_NOT_FOUND")

        seasons = self.movie_repo.get_movie_seasons(movie_id)
        return [s.to_dict() for s in seasons]

    def get_similar_movies(self, movie_id: str, limit: int = 6) -> List[Dict[str, Any]]:
        movie = self.movie_repo.find_movie_by_id(movie_id)
        if not movie:
            raise NotFoundError(f"Movie with ID '{movie_id}' not found", code="MOVIE_NOT_FOUND")

        similar = self.movie_repo.get_similar_movies(movie_id, limit=limit)
        return [
            m.to_dict(genres=self.movie_repo.get_movie_genres(m.id))
            for m in similar
        ]

    def get_trending_movies(self, params: Dict[str, Any]) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        params = params.copy()
        params["sortBy"] = "popularity"
        params["sortOrder"] = "desc"
        return self.list_movies(params)

    def get_featured_movie(self) -> Dict[str, Any]:
        movies, _ = self.movie_repo.list_movies(is_featured=True, limit=1)
        if not movies:
            raise NotFoundError("No featured movie currently available", code="NO_FEATURED_CONTENT")
        featured = movies[0]
        genres = self.movie_repo.get_movie_genres(featured.id)
        return featured.to_dict(genres=genres)

    def get_top_rated_movies(self, params: Dict[str, Any]) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        params = params.copy()
        params["sortBy"] = "rating"
        params["sortOrder"] = "desc"
        return self.list_movies(params)

    def get_new_releases(self, params: Dict[str, Any]) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        params = params.copy()
        params["sortBy"] = "release_year"
        params["sortOrder"] = "desc"
        return self.list_movies(params)

    def get_coming_soon(self, params: Dict[str, Any]) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        params = params.copy()
        params["isComingSoon"] = True
        return self.list_movies(params)

    # --- Genres ---

    def list_genres(self) -> List[Dict[str, Any]]:
        genres = self.movie_repo.list_genres()
        return [g.to_dict() for g in genres]

    def get_genre_detail(self, genre_id: int) -> Dict[str, Any]:
        genre = self.movie_repo.find_genre_by_id(genre_id)
        if not genre:
            raise NotFoundError(f"Genre with ID {genre_id} not found", code="GENRE_NOT_FOUND")
        return genre.to_dict()

    def get_movies_by_genre(
        self,
        genre_id: int,
        params: Dict[str, Any]
    ) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        self.get_genre_detail(genre_id)
        params = params.copy()
        params["genreId"] = genre_id
        return self.list_movies(params)

    # --- People & Filmography ---

    def list_people(self, params: Dict[str, Any]) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        page = params.get("page", 1)
        limit = params.get("limit", 20)
        people, total = self.movie_repo.list_people(page=page, limit=limit)
        total_pages = max(1, math.ceil(total / limit)) if limit > 0 else 1
        data = [p.to_dict() for p in people]
        meta = {
            "page": page,
            "limit": limit,
            "totalItems": total,
            "totalPages": total_pages
        }
        return data, meta

    def get_person_detail(self, person_id: str) -> Dict[str, Any]:
        person = self.movie_repo.find_person_by_id(person_id)
        if not person:
            raise NotFoundError(f"Person with ID '{person_id}' not found", code="PERSON_NOT_FOUND")

        acting = self.movie_repo.get_person_acting_credits(person_id)
        directing = self.movie_repo.get_person_directing_credits(person_id)

        data = person.to_dict()
        data["filmography"] = {
            "asActor": [m.to_dict(genres=self.movie_repo.get_movie_genres(m.id)) for m in acting],
            "asDirector": [m.to_dict(genres=self.movie_repo.get_movie_genres(m.id)) for m in directing]
        }
        return data

    def get_person_movies(self, person_id: str) -> Dict[str, List[Dict[str, Any]]]:
        self.get_person_detail(person_id)
        acting = self.movie_repo.get_person_acting_credits(person_id)
        directing = self.movie_repo.get_person_directing_credits(person_id)
        return {
            "asActor": [m.to_dict(genres=self.movie_repo.get_movie_genres(m.id)) for m in acting],
            "asDirector": [m.to_dict(genres=self.movie_repo.get_movie_genres(m.id)) for m in directing]
        }

    # --- Seasons & Episodes ---

    def get_season_detail(self, season_id: str) -> Dict[str, Any]:
        season = self.movie_repo.find_season_by_id(season_id)
        if not season:
            raise NotFoundError(f"Season with ID '{season_id}' not found", code="SEASON_NOT_FOUND")
        return season.to_dict()

    def get_season_episodes(self, season_id: str) -> List[Dict[str, Any]]:
        self.get_season_detail(season_id)
        episodes = self.movie_repo.get_season_episodes(season_id)
        return [ep.to_dict() for ep in episodes]

    def get_episode_detail(self, episode_id: str) -> Dict[str, Any]:
        episode = self.movie_repo.find_episode_by_id(episode_id)
        if not episode:
            raise NotFoundError(f"Episode with ID '{episode_id}' not found", code="EPISODE_NOT_FOUND")
        return episode.to_dict()

catalog_service = CatalogService()
