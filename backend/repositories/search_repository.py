"""
Thread-safe Search Repository for Flicker Backend
Implements high-speed multi-criteria scoring, tokenized full-text matching,
security guardrails against unbounded queries, and pagination enforcement.
"""

import re
import threading
from typing import Any, Dict, List, Optional, Set, Tuple

from .base import BaseRepository
from .movie_repository import MovieRepository, movie_repository
from ..models.catalog import Movie, Person, Genre

# Compile regex pattern to split tokens while discarding non-alphanumeric punctuation
TOKEN_SPLIT_REGEX = re.compile(r"[\s\-_,.:;!?\"'()\[\]{}]+")

class SearchRepository(BaseRepository):
    def __init__(self, movie_repo: Optional[MovieRepository] = None):
        self.movie_repo = movie_repo or movie_repository
        self._lock = threading.Lock()

    def _tokenize(self, text: str) -> List[str]:
        if not text:
            return []
        cleaned = text.lower().strip()
        tokens = [t for t in TOKEN_SPLIT_REGEX.split(cleaned) if t]
        return tokens

    def _score_movie(self, movie: Movie, query: str, query_tokens: List[str]) -> float:
        """Calculates relevance score of a movie against query tokens."""
        if not query:
            return movie.popularity_score + (movie.rating * 5.0)

        score = 0.0
        title_lower = movie.title.lower()
        orig_title_lower = (movie.original_title or "").lower()
        overview_lower = (movie.overview or "").lower()

        # 1. Exact title match
        if title_lower == query:
            score += 150.0
        elif title_lower.startswith(query):
            score += 80.0
        elif query in title_lower:
            score += 40.0

        if orig_title_lower == query:
            score += 70.0
        elif query in orig_title_lower:
            score += 25.0

        # 2. Token matches
        title_tokens = set(self._tokenize(title_lower))
        for token in query_tokens:
            if token in title_tokens:
                score += 30.0
            elif any(t.startswith(token) for t in title_tokens):
                score += 15.0

        # 3. Overview matches
        overview_tokens = set(self._tokenize(overview_lower))
        for token in query_tokens:
            if token in overview_tokens:
                score += 5.0

        # 4. Tie-breaking quality boost
        score += (movie.rating * 2.0) + (min(movie.popularity_score, 1000.0) * 0.02)
        return score

    def _score_person(self, person: Person, query: str, query_tokens: List[str]) -> float:
        """Calculates relevance score of a person against query tokens."""
        if not query:
            return 1.0

        score = 0.0
        name_lower = person.name.lower()
        orig_name_lower = (person.original_name or "").lower()
        bio_lower = (person.biography or "").lower()

        if name_lower == query:
            score += 150.0
        elif name_lower.startswith(query):
            score += 80.0
        elif query in name_lower:
            score += 40.0

        if orig_name_lower == query:
            score += 70.0
        elif query in orig_name_lower:
            score += 25.0

        name_tokens = set(self._tokenize(name_lower))
        for token in query_tokens:
            if token in name_tokens:
                score += 30.0
            elif any(t.startswith(token) for t in name_tokens):
                score += 15.0

        bio_tokens = set(self._tokenize(bio_lower))
        for token in query_tokens:
            if token in bio_tokens:
                score += 5.0

        return score

    def search_movies(
        self,
        query: str = "",
        genre_id: Optional[int] = None,
        year: Optional[str] = None,
        country: Optional[str] = None,
        min_rating: Optional[float] = None,
        max_rating: Optional[float] = None,
        sort_by: str = "relevance",
        sort_order: str = "desc",
        page: int = 1,
        limit: int = 20
    ) -> Tuple[List[Tuple[Movie, float]], int]:
        """
        Executes movie search with multi-criteria filtering, relevance scoring, and pagination.
        Enforces maximum limit of 50 to prevent unbounded queries.
        """
        clean_query = query.strip().lower()
        query_tokens = self._tokenize(clean_query)

        # Enforce pagination guardrails
        bounded_limit = min(50, max(1, limit))
        bounded_page = max(1, page)

        with self._lock:
            candidates: List[Tuple[Movie, float]] = []

            # Retrieve base pool from MovieRepository
            all_movies = list(self.movie_repo._movies.values())

            for movie in all_movies:
                # Filter by Genre
                if genre_id is not None:
                    movie_genres = self.movie_repo._movie_genres.get(movie.id, set())
                    if genre_id not in movie_genres:
                        continue

                # Filter by Release Year
                if year is not None and str(year).strip():
                    if movie.release_year != str(year).strip():
                        continue

                # Filter by Country
                if country is not None and str(country).strip():
                    if not movie.country or movie.country.strip().lower() != country.strip().lower():
                        continue

                # Filter by Minimum Rating
                if min_rating is not None:
                    if movie.rating < min_rating:
                        continue

                # Filter by Maximum Rating
                if max_rating is not None:
                    if movie.rating > max_rating:
                        continue

                # If query specified, check for text match
                if clean_query:
                    score = self._score_movie(movie, clean_query, query_tokens)
                    if score <= 0.5:
                        continue
                else:
                    score = movie.popularity_score

                candidates.append((movie, score))

            # Sorting
            reverse = (sort_order.lower() != "asc")
            if sort_by == "relevance" and clean_query:
                candidates.sort(key=lambda item: item[1], reverse=True)
            elif sort_by == "rating":
                candidates.sort(key=lambda item: (item[0].rating, item[0].popularity_score), reverse=reverse)
            elif sort_by == "release_year" or sort_by == "release_date":
                candidates.sort(key=lambda item: (item[0].release_year, item[0].release_date or ""), reverse=reverse)
            elif sort_by == "title":
                candidates.sort(key=lambda item: item[0].title.lower(), reverse=reverse)
            else:  # popularity (default fallback)
                candidates.sort(key=lambda item: item[0].popularity_score, reverse=reverse)

            total_count = len(candidates)
            offset = (bounded_page - 1) * bounded_limit
            paginated = candidates[offset : offset + bounded_limit]

            return paginated, total_count

    def search_people(
        self,
        query: str = "",
        page: int = 1,
        limit: int = 20
    ) -> Tuple[List[Tuple[Person, float]], int]:
        """
        Executes people search with relevance scoring and pagination.
        Enforces maximum limit of 50 to prevent unbounded queries.
        """
        clean_query = query.strip().lower()
        query_tokens = self._tokenize(clean_query)

        bounded_limit = min(50, max(1, limit))
        bounded_page = max(1, page)

        with self._lock:
            candidates: List[Tuple[Person, float]] = []
            all_people = list(self.movie_repo._people.values())

            for person in all_people:
                if clean_query:
                    score = self._score_person(person, clean_query, query_tokens)
                    if score <= 0.5:
                        continue
                else:
                    score = 1.0

                candidates.append((person, score))

            # Sort by relevance score desc, then name asc
            candidates.sort(key=lambda item: (item[1], item[0].name.lower()), reverse=True)

            total_count = len(candidates)
            offset = (bounded_page - 1) * bounded_limit
            paginated = candidates[offset : offset + bounded_limit]

            return paginated, total_count

search_repository = SearchRepository()
