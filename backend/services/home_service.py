"""
Flicker Home Feed Service
Aggregates and caches content for the Home screen:
Featured, Hero Carousel, Trending, Popular, Top Rated, New Releases, and Genre sections.
Optimizes queries via deduplication and in-memory TTL caching.
"""

import time
import math
from typing import Any, Dict, List, Optional, Tuple, Set

from .base import BaseService
from ..repositories.movie_repository import MovieRepository, movie_repository
from ..models.catalog import Movie, Genre
from ..utils.cache import TTLCache, home_cache
from ..utils.errors import NotFoundError

class HomeService(BaseService):
    def __init__(
        self,
        repo: Optional[MovieRepository] = None,
        cache: Optional[TTLCache] = None
    ):
        self.movie_repo = repo or movie_repository
        self.cache = cache or home_cache

    def _batch_serialize_movies(self, movies: List[Movie]) -> List[Dict[str, Any]]:
        """Serializes a list of movies with their genres efficiently."""
        serialized = []
        for m in movies:
            genres = self.movie_repo.get_movie_genres(m.id)
            serialized.append(m.to_dict(genres=genres))
        return serialized

    def get_home_feed(self, bypass_cache: bool = False) -> Tuple[Dict[str, Any], str, bool]:
        """
        Retrieves consolidated Home feed.
        Returns: (data_dict, etag, is_cache_hit)
        """
        cache_key = "home_feed_consolidated"
        if not bypass_cache:
            cached = self.cache.get(cache_key)
            if cached is not None:
                val, etag, hit = cached
                return val, etag, True

        # 1. Primary Featured
        featured_movies, _ = self.movie_repo.list_movies(is_featured=True, limit=1)
        featured_movie = featured_movies[0] if featured_movies else None
        featured_dict = None
        if featured_movie:
            genres = self.movie_repo.get_movie_genres(featured_movie.id)
            featured_dict = featured_movie.to_dict(genres=genres)

        # 2. Trending Movies (Popularity desc)
        trending_raw, _ = self.movie_repo.list_movies(sort_by="popularity", sort_order="desc", limit=10)
        trending_list = self._batch_serialize_movies(trending_raw)

        # 3. Hero Carousel (Featured + Top Trending up to 5 items)
        hero_carousel: List[Dict[str, Any]] = []
        seen_ids: Set[str] = set()
        if featured_dict:
            hero_carousel.append(featured_dict)
            seen_ids.add(featured_dict["id"])

        for t in trending_list:
            if t["id"] not in seen_ids:
                hero_carousel.append(t)
                seen_ids.add(t["id"])
            if len(hero_carousel) >= 5:
                break

        # 4. Popular Movies (Combined popularity & vote count)
        popular_raw, _ = self.movie_repo.list_movies(sort_by="popularity", sort_order="desc", limit=10)
        popular_list = self._batch_serialize_movies(popular_raw)

        # 5. Top Rated Movies (Rating desc)
        top_rated_raw, _ = self.movie_repo.list_movies(sort_by="rating", sort_order="desc", limit=10)
        top_rated_list = self._batch_serialize_movies(top_rated_raw)

        # 6. New Releases (Release year desc)
        new_releases_raw, _ = self.movie_repo.list_movies(sort_by="release_year", sort_order="desc", limit=10)
        new_releases_list = self._batch_serialize_movies(new_releases_raw)

        # 7. Genres
        genres_raw = self.movie_repo.list_genres()
        genres_list = [g.to_dict() for g in genres_raw]

        # 8. Genre Sections (Curated movie rows for top genres: Sci-Fi, Action, Drama, Animation)
        target_genre_ids = [878, 28, 18, 16]
        genre_sections = []
        for gid in target_genre_ids:
            genre_obj = self.movie_repo.find_genre_by_id(gid)
            if genre_obj:
                g_movies, _ = self.movie_repo.list_movies(genre_id=gid, limit=6)
                if g_movies:
                    genre_sections.append({
                        "genre": genre_obj.to_dict(),
                        "movies": self._batch_serialize_movies(g_movies)
                    })

        feed_data = {
            "featured": featured_dict,
            "heroCarousel": hero_carousel,
            "trending": trending_list,
            "popular": popular_list,
            "topRated": top_rated_list,
            "newReleases": new_releases_list,
            "genres": genres_list,
            "genreSections": genre_sections
        }

        # Store in cache (60 seconds TTL)
        etag = self.cache.set(cache_key, feed_data, ttl_seconds=60)
        return feed_data, etag, False

    # --- Individual Paginated Sections ---

    def get_featured_section(self) -> Dict[str, Any]:
        movies, _ = self.movie_repo.list_movies(is_featured=True, limit=1)
        if not movies:
            raise NotFoundError("No featured movie available", code="NO_FEATURED_CONTENT")
        featured = movies[0]
        genres = self.movie_repo.get_movie_genres(featured.id)
        return featured.to_dict(genres=genres)

    def get_trending_section(self, page: int = 1, limit: int = 10) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        movies, total = self.movie_repo.list_movies(
            sort_by="popularity",
            sort_order="desc",
            page=page,
            limit=limit
        )
        total_pages = max(1, math.ceil(total / limit)) if limit > 0 else 1
        return self._batch_serialize_movies(movies), {
            "page": page,
            "limit": limit,
            "totalItems": total,
            "totalPages": total_pages
        }

    def get_popular_section(self, page: int = 1, limit: int = 10) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        movies, total = self.movie_repo.list_movies(
            sort_by="popularity",
            sort_order="desc",
            page=page,
            limit=limit
        )
        total_pages = max(1, math.ceil(total / limit)) if limit > 0 else 1
        return self._batch_serialize_movies(movies), {
            "page": page,
            "limit": limit,
            "totalItems": total,
            "totalPages": total_pages
        }

    def get_top_rated_section(self, page: int = 1, limit: int = 10) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        movies, total = self.movie_repo.list_movies(
            sort_by="rating",
            sort_order="desc",
            page=page,
            limit=limit
        )
        total_pages = max(1, math.ceil(total / limit)) if limit > 0 else 1
        return self._batch_serialize_movies(movies), {
            "page": page,
            "limit": limit,
            "totalItems": total,
            "totalPages": total_pages
        }

    def get_new_releases_section(self, page: int = 1, limit: int = 10) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
        movies, total = self.movie_repo.list_movies(
            sort_by="release_year",
            sort_order="desc",
            page=page,
            limit=limit
        )
        total_pages = max(1, math.ceil(total / limit)) if limit > 0 else 1
        return self._batch_serialize_movies(movies), {
            "page": page,
            "limit": limit,
            "totalItems": total,
            "totalPages": total_pages
        }

    def get_genre_section(
        self,
        genre_id: int,
        page: int = 1,
        limit: int = 10
    ) -> Tuple[Dict[str, Any], List[Dict[str, Any]], Dict[str, Any]]:
        genre = self.movie_repo.find_genre_by_id(genre_id)
        if not genre:
            raise NotFoundError(f"Genre with ID {genre_id} not found", code="GENRE_NOT_FOUND")

        movies, total = self.movie_repo.list_movies(
            genre_id=genre_id,
            page=page,
            limit=limit
        )
        total_pages = max(1, math.ceil(total / limit)) if limit > 0 else 1
        return genre.to_dict(), self._batch_serialize_movies(movies), {
            "page": page,
            "limit": limit,
            "totalItems": total,
            "totalPages": total_pages
        }

home_service = HomeService()
