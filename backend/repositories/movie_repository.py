"""
Thread-safe Movie Catalog Repository for Flicker Backend
Supports comprehensive querying, filtering, sorting, pagination, and relational lookups
across Movies, Genres, People, Cast, Directors, Seasons, and Episodes.
"""

import threading
from typing import Any, Dict, List, Optional, Set, Tuple

from ..models.catalog import (
    Movie, Genre, Person, CastMember, Director, Season, Episode
)
from .base import BaseRepository

class MovieRepository(BaseRepository):
    def __init__(self):
        self._lock = threading.Lock()
        
        # Primary storage
        self._movies: Dict[str, Movie] = {}
        self._genres: Dict[int, Genre] = {}
        self._people: Dict[str, Person] = {}
        
        # Relationships
        self._movie_genres: Dict[str, Set[int]] = {}  # movie_id -> Set[genre_id]
        self._movie_cast: Dict[str, List[CastMember]] = {}  # movie_id -> List[CastMember]
        self._movie_directors: Dict[str, List[Director]] = {}  # movie_id -> List[Director]
        
        # Seasons & Episodes
        self._seasons: Dict[str, Season] = {}  # season_id -> Season
        self._movie_seasons: Dict[str, List[str]] = {}  # movie_id -> List[season_id]
        self._episodes: Dict[str, Episode] = {}  # episode_id -> Episode
        
        self._seed_data()

    def _seed_data(self):
        """Populates rich realistic cinematic data from 001_development_seed.sql and MockData.swift."""
        # 1. Seed Genres
        genres_data = [
            (878, "Sci-Fi", "sci-fi"),
            (28, "Action", "action"),
            (18, "Drama", "drama"),
            (12, "Adventure", "adventure"),
            (53, "Thriller", "thriller"),
            (80, "Crime", "crime"),
            (16, "Animation", "animation"),
            (9648, "Mystery", "mystery")
        ]
        for gid, name, slug in genres_data:
            self._genres[gid] = Genre(id=gid, name=name, slug=slug)

        # 2. Seed People
        people_data = [
            ("d1", "Christopher Nolan", "Christopher Edward Nolan", "https://image.tmdb.org/t/p/w185/xuAIuYSmsUzKlUMBFGVZaWsY3Z5.jpg", "Visionary British-American filmmaker renowned for complex non-linear narratives.", "1970-07-30", "London, England"),
            ("d2", "Denis Villeneuve", "Denis Villeneuve", "https://image.tmdb.org/t/p/w185/pdw8x9f4aH7p86uO6nZ4W4z87V5.jpg", "Acclaimed French-Canadian director famous for sci-fi epics.", "1967-10-03", "Trois-Rivières, Quebec, Canada"),
            ("d3", "Bong Joon-ho", "Bong Joon-ho", "https://image.tmdb.org/t/p/w185/8yY6T81d5fC9bY2wZ3j7k0w8GvX.jpg", "Historic South Korean Academy Award and Palme d'Or winning director.", "1969-09-14", "Daegu, South Korea"),
            ("d4", "Hayao Miyazaki", "Hayao Miyazaki", "https://image.tmdb.org/t/p/w185/7c0c1qK5G9xX3r8Y9j5j8g7a8Z9.jpg", "Legendary animator, co-founder of Studio Ghibli.", "1941-01-05", "Tokyo, Japan"),
            ("c1", "Timothée Chalamet", "Timothée Hal Chalamet", "https://image.tmdb.org/t/p/w185/BE2sdjpgsa2rNTFa66f7upkaOP.jpg", "Academy Award-nominated American actor.", "1995-12-27", "New York City, USA"),
            ("c2", "Zendaya", "Zendaya Maree Stoermer Coleman", "https://image.tmdb.org/t/p/w185/so3G5b6eGj3aX8v9g1K5h7b8Z9X.jpg", "Emmy Award-winning American actress and cultural icon.", "1996-09-01", "Oakland, California, USA"),
            ("c3", "Rebecca Ferguson", "Rebecca Louisa Ferguson Sundström", "https://image.tmdb.org/t/p/w185/6NR8H9qJ3k8X7y0G6j8a9b8Z9X1.jpg", "Swedish actress acclaimed for dramatic intensity.", "1983-10-19", "Stockholm, Sweden"),
            ("c4", "Cillian Murphy", "Cillian Murphy", "https://image.tmdb.org/t/p/w185/dm6lG8bY3k9X7w0G6j8a9b8Z9X2.jpg", "Academy Award-winning Irish actor renowned for intense roles.", "1976-05-25", "Douglas, Cork, Ireland"),
            ("c5", "Robert Downey Jr.", "Robert John Downey Jr.", "https://image.tmdb.org/t/p/w185/5q6lG8bY3k9X7w0G6j8a9b8Z9X3.jpg", "Academy Award-winning American actor.", "1965-04-04", "New York City, USA"),
            ("c6", "Emily Blunt", "Emily Olivia Leah Blunt", "https://image.tmdb.org/t/p/w185/8y6lG8bY3k9X7w0G6j8a9b8Z9X4.jpg", "Acclaimed British actress.", "1983-02-23", "London, England"),
            ("c7", "Matthew McConaughey", "Matthew David McConaughey", "https://image.tmdb.org/t/p/w185/9y6lG8bY3k9X7w0G6j8a9b8Z9X5.jpg", "Academy Award-winning actor.", "1969-11-04", "Uvalde, Texas, USA"),
            ("c8", "Anne Hathaway", "Anne Jacqueline Hathaway", "https://image.tmdb.org/t/p/w185/1y6lG8bY3k9X7w0G6j8a9b8Z9X6.jpg", "Academy Award-winning American actress.", "1982-11-12", "Brooklyn, New York, USA"),
            ("c9", "Ryan Gosling", "Ryan Thomas Gosling", "https://image.tmdb.org/t/p/w185/2y6lG8bY3k9X7w0G6j8a9b8Z9X7.jpg", "Oscar-nominated Canadian actor.", "1980-11-12", "London, Ontario, Canada"),
            ("c10", "Harrison Ford", "Harrison Ford", "https://image.tmdb.org/t/p/w185/3y6lG8bY3k9X7w0G6j8a9b8Z9X8.jpg", "Iconic American cultural actor.", "1942-07-13", "Chicago, Illinois, USA"),
            ("c11", "Leonardo DiCaprio", "Leonardo Wilhelm DiCaprio", "https://image.tmdb.org/t/p/w185/4y6lG8bY3k9X7w0G6j8a9b8Z9X9.jpg", "Academy Award-winning American actor.", "1974-11-11", "Los Angeles, California, USA"),
            ("c12", "Christian Bale", "Christian Charles Philip Bale", "https://image.tmdb.org/t/p/w185/7y6lG8bY3k9X7w0G6j8a9b8Z9X0.jpg", "Transformative Academy Award-winning actor.", "1974-01-30", "Haverfordwest, Wales"),
            ("c13", "Heath Ledger", "Heath Andrew Ledger", "https://image.tmdb.org/t/p/w185/8z6lG8bY3k9X7w0G6j8a9b8Z9X1.jpg", "Legendary Academy Award-winning actor.", "1979-04-04", "Perth, Western Australia"),
            ("c14", "Song Kang-ho", "Song Kang-ho", "https://image.tmdb.org/t/p/w185/9z6lG8bY3k9X7w0G6j8a9b8Z9X2.jpg", "Veteran South Korean actor and Cannes Best Actor winner.", "1967-01-17", "Gimhae, South Korea"),
            ("c15", "Robert Pattinson", "Robert Douglas Thomas Pattinson", "https://image.tmdb.org/t/p/w185/1z6lG8bY3k9X7w0G6j8a9b8Z9X3.jpg", "Acclaimed British actor.", "1986-05-13", "London, England")
        ]
        for pid, name, orig, img, bio, bdate, bplace in people_data:
            self._people[pid] = Person(
                id=pid,
                name=name,
                original_name=orig,
                profile_image_url=img,
                biography=bio,
                birth_date=bdate,
                place_of_birth=bplace
            )

        # 3. Seed Movies
        movies_data = [
            Movie(
                id="m_dune2",
                title="Dune: Part Two",
                original_title="Dune: Part Two",
                slug="dune-part-two",
                type="movie",
                overview="Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.",
                release_year="2024",
                release_date="2024-03-01",
                runtime_minutes=166,
                rating=8.5,
                vote_count=4200,
                poster_url="https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg",
                backdrop_url="https://image.tmdb.org/t/p/w1280/xOMo8BRK7PfcJv9JCnx7s5hj0PX.jpg",
                trailer_url="https://www.youtube.com/watch?v=Way9Dexny3w",
                is_featured=True,
                is_coming_soon=False,
                country="United States",
                content_rating="PG-13",
                popularity_score=985.50
            ),
            Movie(
                id="m_oppenheimer",
                title="Oppenheimer",
                original_title="Oppenheimer",
                slug="oppenheimer",
                type="movie",
                overview="The story of J. Robert Oppenheimer’s role in the development of the atomic bomb during World War II.",
                release_year="2023",
                release_date="2023-07-21",
                runtime_minutes=180,
                rating=8.9,
                vote_count=12800,
                poster_url="https://image.tmdb.org/t/p/w500/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg",
                backdrop_url="https://image.tmdb.org/t/p/w1280/fm6KqXpk3M2HVveHwCrBSSBaO0V.jpg",
                trailer_url="https://www.youtube.com/watch?v=uYPbbksJxIg",
                is_featured=False,
                is_coming_soon=False,
                country="United States",
                content_rating="R",
                popularity_score=890.20
            ),
            Movie(
                id="m_interstellar",
                title="Interstellar",
                original_title="Interstellar",
                slug="interstellar",
                type="movie",
                overview="The adventures of a group of explorers who make use of a newly discovered wormhole to surpass the limitations on human space travel.",
                release_year="2014",
                release_date="2014-11-07",
                runtime_minutes=169,
                rating=8.7,
                vote_count=34500,
                poster_url="https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg",
                backdrop_url="https://image.tmdb.org/t/p/w1280/rAiYTsqJJR9voYo4ED0doNuZ1Zg.jpg",
                trailer_url="https://www.youtube.com/watch?v=zSWdZVtXT7E",
                is_featured=False,
                is_coming_soon=False,
                country="United States",
                content_rating="PG-13",
                popularity_score=750.40
            ),
            Movie(
                id="m_dark_knight",
                title="The Dark Knight",
                original_title="The Dark Knight",
                slug="the-dark-knight",
                type="movie",
                overview="Batman raises the stakes in his war on crime with the help of Lt. Jim Gordon and District Attorney Harvey Dent.",
                release_year="2008",
                release_date="2008-07-18",
                runtime_minutes=152,
                rating=9.0,
                vote_count=32000,
                poster_url="https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg",
                backdrop_url="https://image.tmdb.org/t/p/w1280/nMKdUUepR0i5zn0y1T4CsSB5chy.jpg",
                trailer_url="https://www.youtube.com/watch?v=EXeTwQWrcwY",
                is_featured=False,
                is_coming_soon=False,
                country="United States",
                content_rating="PG-13",
                popularity_score=680.10
            ),
            Movie(
                id="m_inception",
                title="Inception",
                original_title="Inception",
                slug="inception",
                type="movie",
                overview="Cobb, a skilled thief who commits corporate espionage by infiltrating the subconscious of his targets.",
                release_year="2010",
                release_date="2010-07-16",
                runtime_minutes=148,
                rating=8.8,
                vote_count=36200,
                poster_url="https://image.tmdb.org/t/p/w500/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg",
                backdrop_url="https://image.tmdb.org/t/p/w1280/8ZTVqvKDQ8emSGUEMjsS4yHAwrp.jpg",
                trailer_url="https://www.youtube.com/watch?v=YoHD9XEInc0",
                is_featured=False,
                is_coming_soon=False,
                country="United States",
                content_rating="PG-13",
                popularity_score=620.80
            ),
            Movie(
                id="m_br2049",
                title="Blade Runner 2049",
                original_title="Blade Runner 2049",
                slug="blade-runner-2049",
                type="movie",
                overview="Thirty years after the events of the first film, a new blade runner unearths a long-buried secret.",
                release_year="2017",
                release_date="2017-10-06",
                runtime_minutes=164,
                rating=8.0,
                vote_count=13500,
                poster_url="https://image.tmdb.org/t/p/w500/gajva2L0rPYkEWjzgFlBXCAVBE5.jpg",
                backdrop_url="https://image.tmdb.org/t/p/w1280/ilRyazdMJwN05exqhwK4tMKBYZs.jpg",
                trailer_url="https://www.youtube.com/watch?v=gCcx85zbxz4",
                is_featured=False,
                is_coming_soon=False,
                country="United States",
                content_rating="R",
                popularity_score=540.30
            ),
            Movie(
                id="m_parasite",
                title="Parasite",
                original_title="Gisaengchung",
                slug="parasite",
                type="movie",
                overview="All unemployed, Ki-taek's family takes peculiar interest in the wealthy and glamorous Parks.",
                release_year="2019",
                release_date="2019-05-30",
                runtime_minutes=132,
                rating=8.5,
                vote_count=17800,
                poster_url="https://image.tmdb.org/t/p/w500/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg",
                backdrop_url="https://image.tmdb.org/t/p/w1280/TU9NIjwzjoKPwQHoHshkFcQUCG.jpg",
                trailer_url="https://www.youtube.com/watch?v=5xH0RzeSojI",
                is_featured=False,
                is_coming_soon=False,
                country="South Korea",
                content_rating="R",
                popularity_score=510.90
            ),
            Movie(
                id="m_spirited_away",
                title="Spirited Away",
                original_title="Sen to Chihiro no Kamikakushi",
                slug="spirited-away",
                type="movie",
                overview="A 10-year-old girl wanders into a world ruled by gods, witches, and spirits, where humans are changed into beasts.",
                release_year="2001",
                release_date="2001-07-20",
                runtime_minutes=125,
                rating=8.6,
                vote_count=16500,
                poster_url="https://image.tmdb.org/t/p/w500/39wmItIWsg5sZMyRUHLkWBcuVCM.jpg",
                backdrop_url="https://image.tmdb.org/t/p/w1280/Ab8mkHmkYADjU7wQiOkia9BzGvS.jpg",
                trailer_url="https://www.youtube.com/watch?v=ByXuk9QqQkk",
                is_featured=False,
                is_coming_soon=False,
                country="Japan",
                content_rating="PG",
                popularity_score=480.00
            ),
            Movie(
                id="m_mickey17",
                title="Mickey 17",
                original_title="Mickey 17",
                slug="mickey-17",
                type="movie",
                overview="An expendable employee on a human expedition sent to colonize the ice world refuses to let his clone replacement take his place.",
                release_year="2025",
                release_date="2025-01-31",
                runtime_minutes=139,
                rating=0.0,
                vote_count=0,
                poster_url="https://image.tmdb.org/t/p/w500/edKpE9B5qN3e559OuMCLZdW1iBZ.jpg",
                backdrop_url="https://image.tmdb.org/t/p/w1280/hZkgoQYus5vegHoetLkCJzb17zJ.jpg",
                trailer_url="https://www.youtube.com/watch?v=osYpGs1XJj0",
                is_featured=False,
                is_coming_soon=True,
                country="United States",
                content_rating="R",
                popularity_score=320.00
            ),
            # 1 TV Series to test Seasons and Episodes
            Movie(
                id="s_arcane",
                title="Arcane",
                original_title="Arcane: League of Legends",
                slug="arcane",
                type="series",
                overview="Set in the utopian region of Piltover and the oppressed underground of Zaun, the story follows the origins of two iconic League champions-and the power that will tear them apart.",
                release_year="2021",
                release_date="2021-11-06",
                runtime_minutes=42,
                rating=9.0,
                vote_count=21500,
                poster_url="https://image.tmdb.org/t/p/w500/fq2fqH6sE2f2P8V9k1K5h7b8Z9X.jpg",
                backdrop_url="https://image.tmdb.org/t/p/w1280/rkB4k8qV9k1K5h7b8Z9X12345.jpg",
                trailer_url="https://www.youtube.com/watch?v=fXmAurh012s",
                is_featured=True,
                is_coming_soon=False,
                country="United States",
                content_rating="TV-14",
                popularity_score=940.00
            )
        ]
        for m in movies_data:
            self._movies[m.id] = m

        # 4. Link Movie Genres
        movie_genre_map = {
            "m_dune2": [878, 12, 18],
            "m_oppenheimer": [18],
            "m_interstellar": [878, 18, 12],
            "m_dark_knight": [28, 80, 18],
            "m_inception": [28, 878, 12],
            "m_br2049": [878, 18, 53],
            "m_parasite": [18, 53, 80],
            "m_spirited_away": [16, 12],
            "m_mickey17": [878, 12],
            "s_arcane": [16, 28, 878]
        }
        for mid, gids in movie_genre_map.items():
            self._movie_genres[mid] = set(gids)

        # 5. Link Directors
        director_map = {
            "m_dune2": ["d2"],
            "m_oppenheimer": ["d1"],
            "m_interstellar": ["d1"],
            "m_dark_knight": ["d1"],
            "m_inception": ["d1"],
            "m_br2049": ["d2"],
            "m_parasite": ["d3"],
            "m_spirited_away": ["d4"],
            "m_mickey17": ["d3"],
            "s_arcane": ["d2"]
        }
        for mid, pids in director_map.items():
            self._movie_directors[mid] = [
                Director(movie_id=mid, person_id=pid, person=self._people.get(pid))
                for pid in pids
            ]

        # 6. Link Cast Members
        cast_data = [
            ("m_dune2", "c1", "Paul Atreides", 0),
            ("m_dune2", "c2", "Chani", 1),
            ("m_dune2", "c3", "Lady Jessica", 2),
            ("m_oppenheimer", "c4", "J. Robert Oppenheimer", 0),
            ("m_oppenheimer", "c5", "Lewis Strauss", 1),
            ("m_oppenheimer", "c6", "Katherine Oppenheimer", 2),
            ("m_interstellar", "c7", "Joseph Cooper", 0),
            ("m_interstellar", "c8", "Dr. Amelia Brand", 1),
            ("m_dark_knight", "c12", "Bruce Wayne / Batman", 0),
            ("m_dark_knight", "c13", "Joker", 1),
            ("m_inception", "c11", "Dom Cobb", 0),
            ("m_br2049", "c9", "Officer K", 0),
            ("m_br2049", "c10", "Rick Deckard", 1),
            ("m_parasite", "c14", "Kim Ki-taek", 0),
            ("m_mickey17", "c15", "Mickey Barnes", 0),
            ("s_arcane", "c1", "Jayce Talis (voice)", 0)
        ]
        for mid, pid, char_name, order_idx in cast_data:
            if mid not in self._movie_cast:
                self._movie_cast[mid] = []
            cm = CastMember(
                id=f"cast-{mid}-{pid}",
                movie_id=mid,
                person_id=pid,
                character_name=char_name,
                order_index=order_idx,
                person=self._people.get(pid)
            )
            self._movie_cast[mid].append(cm)

        # 7. Seed Seasons & Episodes (for s_arcane)
        episodes_s1 = [
            Episode(id="ep_arcane_s1_1", season_id="season_arcane_1", episode_number=1, title="Welcome to the Playground", overview="Orphaned sisters Vi and Powder bring trouble to Zaun's underground.", runtime_minutes=42, air_date="2021-11-06"),
            Episode(id="ep_arcane_s1_2", season_id="season_arcane_1", episode_number=2, title="Some Mysteries Are Better Left Unsolved", overview="Idealistic inventor Jayce attempts to harness magic through science.", runtime_minutes=41, air_date="2021-11-06"),
            Episode(id="ep_arcane_s1_3", season_id="season_arcane_1", episode_number=3, title="The Base Violence Necessary for Change", overview="An epic showdown between old rivals leads to a fateful transformation.", runtime_minutes=44, air_date="2021-11-06")
        ]
        season_1 = Season(
            id="season_arcane_1",
            movie_id="s_arcane",
            season_number=1,
            title="Season 1",
            overview="The origin story of two iconic League champions set in Piltover and Zaun.",
            episodes=episodes_s1,
            air_date="2021-11-06"
        )
        for ep in episodes_s1:
            self._episodes[ep.id] = ep

        episodes_s2 = [
            Episode(id="ep_arcane_s2_1", season_id="season_arcane_2", episode_number=1, title="Heavy Is the Crown", overview="In the wake of the Council attack, tensions escalate toward all-out war.", runtime_minutes=45, air_date="2024-11-09"),
            Episode(id="ep_arcane_s2_2", season_id="season_arcane_2", episode_number=2, title="Watch It All Burn", overview="Vi and Caitlyn investigate deep underground while Jinx plots her next move.", runtime_minutes=43, air_date="2024-11-09")
        ]
        season_2 = Season(
            id="season_arcane_2",
            movie_id="s_arcane",
            season_number=2,
            title="Season 2",
            overview="The dramatic conclusion to the conflict between Piltover and Zaun.",
            episodes=episodes_s2,
            air_date="2024-11-09"
        )
        for ep in episodes_s2:
            self._episodes[ep.id] = ep

        self._seasons[season_1.id] = season_1
        self._seasons[season_2.id] = season_2
        self._movie_seasons["s_arcane"] = [season_1.id, season_2.id]

    def reset_for_tests(self):
        """Restores repository data to clean seed state for reproducible testing."""
        with self._lock:
            self._movies.clear()
            self._genres.clear()
            self._people.clear()
            self._movie_genres.clear()
            self._movie_cast.clear()
            self._movie_directors.clear()
            self._seasons.clear()
            self._movie_seasons.clear()
            self._episodes.clear()
            self._seed_data()

    # --- Movie Lookups & Filtering ---

    def list_movies(
        self,
        genre_id: Optional[int] = None,
        content_type: Optional[str] = None,
        release_year: Optional[str] = None,
        is_featured: Optional[bool] = None,
        is_coming_soon: Optional[bool] = None,
        min_rating: Optional[float] = None,
        sort_by: str = "popularity",
        sort_order: str = "desc",
        page: int = 1,
        limit: int = 20
    ) -> Tuple[List[Movie], int]:
        """Lists movies matching filters with sorting and pagination."""
        with self._lock:
            results = list(self._movies.values())

            # Filtering
            if genre_id is not None:
                results = [
                    m for m in results
                    if genre_id in self._movie_genres.get(m.id, set())
                ]

            if content_type is not None:
                results = [m for m in results if m.type == content_type]

            if release_year is not None:
                results = [m for m in results if m.release_year == str(release_year)]

            if is_featured is not None:
                results = [m for m in results if m.is_featured == is_featured]

            if is_coming_soon is not None:
                results = [m for m in results if m.is_coming_soon == is_coming_soon]

            if min_rating is not None:
                results = [m for m in results if m.rating >= min_rating]

            # Sorting
            reverse = (sort_order.lower() != "asc")
            if sort_by == "rating":
                results.sort(key=lambda m: (m.rating, m.popularity_score), reverse=reverse)
            elif sort_by == "release_year":
                results.sort(key=lambda m: (m.release_year, m.release_date or ""), reverse=reverse)
            elif sort_by == "title":
                results.sort(key=lambda m: m.title.lower(), reverse=reverse)
            elif sort_by == "release_date":
                results.sort(key=lambda m: m.release_date or "", reverse=reverse)
            else:  # popularity (default)
                results.sort(key=lambda m: m.popularity_score, reverse=reverse)

            total_items = len(results)

            # Pagination
            offset = (page - 1) * limit
            paginated = results[offset : offset + limit]

            return paginated, total_items

    def find_movie_by_id(self, movie_id: str) -> Optional[Movie]:
        with self._lock:
            return self._movies.get(movie_id)

    def get_complete_movie_detail_aggregate(self, movie_id: str) -> Optional[Dict[str, Any]]:
        """
        Fetches the complete movie detail aggregate in a single thread-safe lookup.
        Prevents N+1 query problems by batch-assembling in one pass:
        - Movie metadata
        - Movie genres
        - Movie cast with Person details
        - Movie directors with Person details
        - Seasons and nested Episodes
        - Similar movies (by shared genres and popularity) with their genres
        """
        with self._lock:
            movie = self._movies.get(movie_id)
            if not movie:
                return None

            # 1. Genres
            genre_ids = self._movie_genres.get(movie_id, set())
            genres = [self._genres[gid] for gid in genre_ids if gid in self._genres]

            # 2. Cast (sorted by order_index)
            cast = list(self._movie_cast.get(movie_id, []))
            cast.sort(key=lambda c: c.order_index)

            # 3. Directors
            directors = list(self._movie_directors.get(movie_id, []))

            # 4. Seasons & Episodes
            season_ids = self._movie_seasons.get(movie_id, [])
            seasons = [self._seasons[sid] for sid in season_ids if sid in self._seasons]
            seasons.sort(key=lambda s: s.season_number)

            # 5. Similar Movies (avoid N+1 by batch-resolving genres)
            similar_movies: List[Dict[str, Any]] = []
            if genre_ids:
                candidates = []
                for mid, m in self._movies.items():
                    if mid == movie_id:
                        continue
                    shared = len(genre_ids.intersection(self._movie_genres.get(mid, set())))
                    if shared > 0:
                        candidates.append((shared, m.popularity_score, m))
                candidates.sort(key=lambda item: (item[0], item[1]), reverse=True)
                for _, _, sm in candidates[:6]:
                    sm_genre_ids = self._movie_genres.get(sm.id, set())
                    sm_genres = [self._genres[gid] for gid in sm_genre_ids if gid in self._genres]
                    similar_movies.append(sm.to_dict(genres=sm_genres))

            return movie.to_dict(
                genres=genres,
                cast=cast,
                directors=directors,
                seasons=seasons,
                similar_movies=similar_movies
            )

    def get_movie_genres(self, movie_id: str) -> List[Genre]:
        with self._lock:
            genre_ids = self._movie_genres.get(movie_id, set())
            return [self._genres[gid] for gid in genre_ids if gid in self._genres]

    def get_movie_cast(self, movie_id: str) -> List[CastMember]:
        with self._lock:
            cast = list(self._movie_cast.get(movie_id, []))
            cast.sort(key=lambda c: c.order_index)
            return cast

    def get_movie_directors(self, movie_id: str) -> List[Director]:
        with self._lock:
            return list(self._movie_directors.get(movie_id, []))

    def get_movie_seasons(self, movie_id: str) -> List[Season]:
        with self._lock:
            season_ids = self._movie_seasons.get(movie_id, [])
            seasons = [self._seasons[sid] for sid in season_ids if sid in self._seasons]
            seasons.sort(key=lambda s: s.season_number)
            return seasons

    def get_similar_movies(self, movie_id: str, limit: int = 6) -> List[Movie]:
        """Calculates similar movies based on shared genres and popularity ranking."""
        with self._lock:
            target_genres = self._movie_genres.get(movie_id, set())
            if not target_genres:
                return []

            candidates = []
            for mid, m in self._movies.items():
                if mid == movie_id:
                    continue
                shared = len(target_genres.intersection(self._movie_genres.get(mid, set())))
                if shared > 0:
                    candidates.append((shared, m.popularity_score, m))

            # Sort by number of shared genres desc, then popularity desc
            candidates.sort(key=lambda item: (item[0], item[1]), reverse=True)
            return [item[2] for item in candidates[:limit]]

    # --- Genre Lookups ---

    def list_genres(self) -> List[Genre]:
        with self._lock:
            genres = list(self._genres.values())
            genres.sort(key=lambda g: g.name)
            return genres

    def find_genre_by_id(self, genre_id: int) -> Optional[Genre]:
        with self._lock:
            return self._genres.get(genre_id)

    # --- People & Credits Lookups ---

    def list_people(self, page: int = 1, limit: int = 20) -> Tuple[List[Person], int]:
        with self._lock:
            people = list(self._people.values())
            people.sort(key=lambda p: p.name)
            total = len(people)
            offset = (page - 1) * limit
            return people[offset : offset + limit], total

    def find_person_by_id(self, person_id: str) -> Optional[Person]:
        with self._lock:
            return self._people.get(person_id)

    def get_person_acting_credits(self, person_id: str) -> List[Movie]:
        with self._lock:
            movie_ids = set()
            for mid, cast_list in self._movie_cast.items():
                for cm in cast_list:
                    if cm.person_id == person_id:
                        movie_ids.add(mid)
            return [self._movies[mid] for mid in movie_ids if mid in self._movies]

    def get_person_directing_credits(self, person_id: str) -> List[Movie]:
        with self._lock:
            movie_ids = set()
            for mid, d_list in self._movie_directors.items():
                for d in d_list:
                    if d.person_id == person_id:
                        movie_ids.add(mid)
            return [self._movies[mid] for mid in movie_ids if mid in self._movies]

    # --- Seasons & Episodes Lookups ---

    def find_season_by_id(self, season_id: str) -> Optional[Season]:
        with self._lock:
            return self._seasons.get(season_id)

    def find_episode_by_id(self, episode_id: str) -> Optional[Episode]:
        with self._lock:
            return self._episodes.get(episode_id)

    def get_season_episodes(self, season_id: str) -> List[Episode]:
        with self._lock:
            season = self._seasons.get(season_id)
            if not season:
                return []
            episodes = list(season.episodes)
            episodes.sort(key=lambda e: e.episode_number)
            return episodes

movie_repository = MovieRepository()
