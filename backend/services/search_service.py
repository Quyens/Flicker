"""
Flicker Search Service
Coordinates multi-dimensional movie and people search, relevance scoring,
TTL search result caching, and pagination envelope formatting.
"""

import math
from typing import Any, Dict, List, Optional, Tuple

from .base import BaseService
from ..repositories.search_repository import SearchRepository, search_repository
from ..repositories.movie_repository import MovieRepository, movie_repository
from ..utils.cache import TTLCache

# Dedicated Search Cache with 30-second TTL to prevent excessive repeated queries
search_cache = TTLCache(default_ttl_seconds=30)

class SearchService(BaseService):
    def __init__(
        self,
        search_repo: Optional[SearchRepository] = None,
        movie_repo: Optional[MovieRepository] = None,
        cache: Optional[TTLCache] = None
    ):
        self.search_repo = search_repo or search_repository
        self.movie_repo = movie_repo or movie_repository
        self.cache = cache or search_cache

    def _build_cache_key(self, prefix: str, params: Dict[str, Any]) -> str:
        parts = [prefix]
        for k in sorted(params.keys()):
            parts.append(f"{k}:{params[k]}")
        return "|".join(parts)

    def search_unified(
        self,
        params: Dict[str, Any],
        bypass_cache: bool = False
    ) -> Tuple[Dict[str, Any], Dict[str, Any]]:
        """
        Executes unified search querying both Movies and People.
        Returns: (data_dict, meta_dict)
        """
        cache_key = self._build_cache_key("unified", params)
        if not bypass_cache:
            cached = self.cache.get(cache_key)
            if cached is not None:
                cached_data, etag, _ = cached
                meta = cached_data.get("meta", {}).copy()
                meta["cached"] = True
                meta["etag"] = etag
                return cached_data.get("results", {}), meta

        query = params.get("query", "")
        page = params.get("page", 1)
        limit = params.get("limit", 20)

        # 1. Search Movies
        movie_tuples, total_movies = self.search_repo.search_movies(
            query=query,
            genre_id=params.get("genreId"),
            year=params.get("year"),
            country=params.get("country"),
            min_rating=params.get("minRating"),
            max_rating=params.get("maxRating"),
            sort_by=params.get("sortBy", "relevance"),
            sort_order=params.get("sortOrder", "desc"),
            page=page,
            limit=limit
        )

        serialized_movies = []
        for movie, score in movie_tuples:
            genres = self.movie_repo.get_movie_genres(movie.id)
            m_dict = movie.to_dict(genres=genres)
            m_dict["searchRelevance"] = round(score, 2)
            serialized_movies.append(m_dict)

        # 2. Search People
        people_tuples, total_people = self.search_repo.search_people(
            query=query,
            page=page,
            limit=limit
        )

        serialized_people = []
        for person, score in people_tuples:
            p_dict = person.to_dict()
            p_dict["searchRelevance"] = round(score, 2)
            serialized_people.append(p_dict)

        results = {
            "movies": serialized_movies,
            "people": serialized_people
        }

        total_pages_movies = max(1, math.ceil(total_movies / limit)) if limit > 0 else 1
        total_pages_people = max(1, math.ceil(total_people / limit)) if limit > 0 else 1

        meta = {
            "query": query,
            "page": page,
            "limit": limit,
            "totalMovies": total_movies,
            "totalPeople": total_people,
            "totalPagesMovies": total_pages_movies,
            "totalPagesPeople": total_pages_people,
            "cached": False
        }

        # Cache unified result
        etag = self.cache.set(cache_key, {"results": results, "meta": meta}, ttl_seconds=30)
        meta["etag"] = etag

        return results, meta

    def search_movies(
        self,
        params: Dict[str, Any],
        bypass_cache: bool = False
    ) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        """
        Executes dedicated movie search with filtering and pagination.
        Returns: (movies_list, meta_dict)
        """
        cache_key = self._build_cache_key("movies", params)
        if not bypass_cache:
            cached = self.cache.get(cache_key)
            if cached is not None:
                cached_data, etag, _ = cached
                meta = cached_data.get("meta", {}).copy()
                meta["cached"] = True
                meta["etag"] = etag
                return cached_data.get("movies", []), meta

        query = params.get("query", "")
        page = params.get("page", 1)
        limit = params.get("limit", 20)

        movie_tuples, total_movies = self.search_repo.search_movies(
            query=query,
            genre_id=params.get("genreId"),
            year=params.get("year"),
            country=params.get("country"),
            min_rating=params.get("minRating"),
            max_rating=params.get("maxRating"),
            sort_by=params.get("sortBy", "relevance"),
            sort_order=params.get("sortOrder", "desc"),
            page=page,
            limit=limit
        )

        serialized_movies = []
        for movie, score in movie_tuples:
            genres = self.movie_repo.get_movie_genres(movie.id)
            m_dict = movie.to_dict(genres=genres)
            m_dict["searchRelevance"] = round(score, 2)
            serialized_movies.append(m_dict)

        total_pages = max(1, math.ceil(total_movies / limit)) if limit > 0 else 1
        meta = {
            "query": query,
            "page": page,
            "limit": limit,
            "totalItems": total_movies,
            "totalPages": total_pages,
            "cached": False
        }

        etag = self.cache.set(cache_key, {"movies": serialized_movies, "meta": meta}, ttl_seconds=30)
        meta["etag"] = etag

        return serialized_movies, meta

    def search_people(
        self,
        params: Dict[str, Any],
        bypass_cache: bool = False
    ) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        """
        Executes dedicated people search with pagination.
        Returns: (people_list, meta_dict)
        """
        cache_key = self._build_cache_key("people", params)
        if not bypass_cache:
            cached = self.cache.get(cache_key)
            if cached is not None:
                cached_data, etag, _ = cached
                meta = cached_data.get("meta", {}).copy()
                meta["cached"] = True
                meta["etag"] = etag
                return cached_data.get("people", []), meta

        query = params.get("query", "")
        page = params.get("page", 1)
        limit = params.get("limit", 20)

        people_tuples, total_people = self.search_repo.search_people(
            query=query,
            page=page,
            limit=limit
        )

        serialized_people = []
        for person, score in people_tuples:
            p_dict = person.to_dict()
            p_dict["searchRelevance"] = round(score, 2)
            serialized_people.append(p_dict)

        total_pages = max(1, math.ceil(total_people / limit)) if limit > 0 else 1
        meta = {
            "query": query,
            "page": page,
            "limit": limit,
            "totalItems": total_people,
            "totalPages": total_pages,
            "cached": False
        }

        etag = self.cache.set(cache_key, {"people": serialized_people, "meta": meta}, ttl_seconds=30)
        meta["etag"] = etag

        return serialized_people, meta

search_service = SearchService()
