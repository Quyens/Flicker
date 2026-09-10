"""
Catalog Domain Models: Movie, Genre, Person, CastMember, Director, Season, Episode
"""

import time
from typing import Any, Dict, List, Optional

class Genre:
    def __init__(self, id: int, name: str, slug: str, created_at: Optional[float] = None):
        self.id = id
        self.name = name.strip()
        self.slug = slug.strip().lower()
        self.created_at = created_at or time.time()

    def to_dict(self) -> Dict[str, Any]:
        return {
            "id": self.id,
            "name": self.name,
            "slug": self.slug
        }

class Person:
    def __init__(
        self,
        id: str,
        name: str,
        original_name: Optional[str] = None,
        profile_image_url: Optional[str] = None,
        biography: Optional[str] = None,
        birth_date: Optional[str] = None,
        place_of_birth: Optional[str] = None,
        created_at: Optional[float] = None,
        updated_at: Optional[float] = None
    ):
        self.id = id
        self.name = name.strip()
        self.original_name = original_name
        self.profile_image_url = profile_image_url
        self.biography = biography
        self.birth_date = birth_date
        self.place_of_birth = place_of_birth
        self.created_at = created_at or time.time()
        self.updated_at = updated_at or time.time()

    def to_dict(self) -> Dict[str, Any]:
        return {
            "id": self.id,
            "name": self.name,
            "originalName": self.original_name,
            "profileImageUrl": self.profile_image_url,
            "biography": self.biography,
            "birthDate": self.birth_date,
            "placeOfBirth": self.place_of_birth
        }

class CastMember:
    def __init__(
        self,
        id: str,
        movie_id: str,
        person_id: str,
        character_name: str,
        order_index: int = 0,
        person: Optional[Person] = None
    ):
        self.id = id
        self.movie_id = movie_id
        self.person_id = person_id
        self.character_name = character_name
        self.order_index = order_index
        self.person = person

    def to_dict(self) -> Dict[str, Any]:
        return {
            "id": self.id,
            "movieId": self.movie_id,
            "personId": self.person_id,
            "name": self.person.name if self.person else "",
            "characterName": self.character_name,
            "orderIndex": self.order_index,
            "profileImageUrl": self.person.profile_image_url if self.person else None
        }

class Director:
    def __init__(self, movie_id: str, person_id: str, person: Optional[Person] = None):
        self.movie_id = movie_id
        self.person_id = person_id
        self.person = person

    def to_dict(self) -> Dict[str, Any]:
        return {
            "personId": self.person_id,
            "name": self.person.name if self.person else "",
            "profileImageUrl": self.person.profile_image_url if self.person else None
        }

class Episode:
    def __init__(
        self,
        id: str,
        season_id: str,
        episode_number: int,
        title: str,
        overview: str = "",
        runtime_minutes: Optional[int] = None,
        still_url: Optional[str] = None,
        air_date: Optional[str] = None,
        created_at: Optional[float] = None
    ):
        self.id = id
        self.season_id = season_id
        self.episode_number = episode_number
        self.title = title
        self.overview = overview
        self.runtime_minutes = runtime_minutes
        self.still_url = still_url
        self.air_date = air_date
        self.created_at = created_at or time.time()

    def to_dict(self) -> Dict[str, Any]:
        return {
            "id": self.id,
            "seasonId": self.season_id,
            "episodeNumber": self.episode_number,
            "title": self.title,
            "overview": self.overview,
            "runtimeMinutes": self.runtime_minutes,
            "stillUrl": self.still_url,
            "airDate": self.air_date
        }

class Season:
    def __init__(
        self,
        id: str,
        movie_id: str,
        season_number: int,
        title: str,
        overview: str = "",
        poster_url: Optional[str] = None,
        air_date: Optional[str] = None,
        episodes: Optional[List[Episode]] = None,
        created_at: Optional[float] = None
    ):
        self.id = id
        self.movie_id = movie_id
        self.season_number = season_number
        self.title = title
        self.overview = overview
        self.poster_url = poster_url
        self.air_date = air_date
        self.episodes = episodes or []
        self.created_at = created_at or time.time()

    def to_dict(self) -> Dict[str, Any]:
        return {
            "id": self.id,
            "movieId": self.movie_id,
            "seasonNumber": self.season_number,
            "title": self.title,
            "overview": self.overview,
            "posterUrl": self.poster_url,
            "airDate": self.air_date,
            "episodeCount": len(self.episodes),
            "episodes": [ep.to_dict() for ep in self.episodes]
        }

class Movie:
    def __init__(
        self,
        id: str,
        title: str,
        original_title: Optional[str] = None,
        slug: str = "",
        type: str = "movie",
        overview: str = "",
        release_year: str = "",
        release_date: Optional[str] = None,
        runtime_minutes: Optional[int] = None,
        rating: float = 0.0,
        vote_count: int = 0,
        poster_url: Optional[str] = None,
        backdrop_url: Optional[str] = None,
        trailer_url: Optional[str] = None,
        is_featured: bool = False,
        is_coming_soon: bool = False,
        country: Optional[str] = None,
        content_rating: str = "PG-13",
        popularity_score: float = 0.0,
        metadata: Optional[Dict[str, Any]] = None,
        created_at: Optional[float] = None,
        updated_at: Optional[float] = None
    ):
        self.id = id
        self.title = title
        self.original_title = original_title
        self.slug = slug
        self.type = type
        self.overview = overview
        self.release_year = release_year
        self.release_date = release_date
        self.runtime_minutes = runtime_minutes
        self.rating = round(float(rating), 1)
        self.vote_count = int(vote_count)
        self.poster_url = poster_url
        self.backdrop_url = backdrop_url
        self.trailer_url = trailer_url
        self.is_featured = bool(is_featured)
        self.is_coming_soon = bool(is_coming_soon)
        self.country = country
        self.content_rating = content_rating
        self.popularity_score = round(float(popularity_score), 2)
        self.metadata = metadata or {}
        self.created_at = created_at or time.time()
        self.updated_at = updated_at or time.time()

    def to_dict(
        self,
        genres: Optional[List[Genre]] = None,
        cast: Optional[List[CastMember]] = None,
        directors: Optional[List[Director]] = None,
        seasons: Optional[List[Season]] = None,
        similar_movies: Optional[List[Dict[str, Any]]] = None
    ) -> Dict[str, Any]:
        data = {
            "id": self.id,
            "title": self.title,
            "originalTitle": self.original_title,
            "slug": self.slug,
            "type": self.type,
            "overview": self.overview,
            "releaseYear": self.release_year,
            "releaseDate": self.release_date,
            "runtimeMinutes": self.runtime_minutes,
            "rating": self.rating,
            "voteCount": self.vote_count,
            "posterUrl": self.poster_url,
            "backdropUrl": self.backdrop_url,
            "trailerUrl": self.trailer_url,
            "isFeatured": self.is_featured,
            "isComingSoon": self.is_coming_soon,
            "country": self.country,
            "contentRating": self.content_rating,
            "popularityScore": self.popularity_score
        }
        if genres is not None:
            data["genres"] = [g.to_dict() for g in genres]
        if cast is not None:
            data["cast"] = [c.to_dict() for c in cast]
        if directors is not None:
            data["directors"] = [d.to_dict() for d in directors]
            data["director"] = directors[0].to_dict() if len(directors) > 0 else None
        if seasons is not None:
            data["seasons"] = [s.to_dict() for s in seasons]
        if similar_movies is not None:
            data["similarMovies"] = similar_movies
        return data

