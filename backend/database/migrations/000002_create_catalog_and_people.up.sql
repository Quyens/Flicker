-- Migration 000002: Create Catalog and People Tables
-- Up Migration

-- Table: genres
CREATE TABLE IF NOT EXISTS genres (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table: movies
CREATE TABLE IF NOT EXISTS movies (
    id VARCHAR(100) PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    original_title VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL UNIQUE,
    type VARCHAR(20) NOT NULL DEFAULT 'movie' CHECK (type IN ('movie', 'series')),
    overview TEXT NOT NULL DEFAULT '',
    release_year VARCHAR(4) NOT NULL,
    release_date DATE NULL,
    runtime_minutes INT NULL,
    rating NUMERIC(3, 1) NOT NULL DEFAULT 0.0 CHECK (rating >= 0.0 AND rating <= 10.0),
    vote_count INT NOT NULL DEFAULT 0 CHECK (vote_count >= 0),
    poster_url TEXT NULL,
    backdrop_url TEXT NULL,
    trailer_url TEXT NULL,
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    is_coming_soon BOOLEAN NOT NULL DEFAULT FALSE,
    country VARCHAR(100) NULL,
    content_rating VARCHAR(20) NOT NULL DEFAULT 'PG-13',
    popularity_score NUMERIC(10, 2) NOT NULL DEFAULT 0.0,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_movies_is_featured ON movies(is_featured) WHERE is_featured = TRUE;
CREATE INDEX IF NOT EXISTS idx_movies_is_coming_soon ON movies(is_coming_soon) WHERE is_coming_soon = TRUE;
CREATE INDEX IF NOT EXISTS idx_movies_rating_popularity ON movies(rating DESC, popularity_score DESC);
CREATE INDEX IF NOT EXISTS idx_movies_release_year ON movies(release_year);
CREATE INDEX IF NOT EXISTS idx_movies_slug ON movies(slug);

-- Table: movie_genres (Many-to-Many relationship)
CREATE TABLE IF NOT EXISTS movie_genres (
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    genre_id INT NOT NULL REFERENCES genres(id) ON DELETE CASCADE,
    PRIMARY KEY (movie_id, genre_id)
);

CREATE INDEX IF NOT EXISTS idx_movie_genres_genre_id ON movie_genres(genre_id);

-- Table: people (Actors, Directors, Crew)
CREATE TABLE IF NOT EXISTS people (
    id VARCHAR(100) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    original_name VARCHAR(255) NULL,
    profile_image_url TEXT NULL,
    biography TEXT NULL,
    birth_date DATE NULL,
    place_of_birth VARCHAR(255) NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_people_name ON people(name);

-- Table: movie_cast
CREATE TABLE IF NOT EXISTS movie_cast (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    person_id VARCHAR(100) NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    character_name VARCHAR(255) NOT NULL,
    order_index INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (movie_id, person_id, character_name)
);

CREATE INDEX IF NOT EXISTS idx_movie_cast_movie_order ON movie_cast(movie_id, order_index ASC);
CREATE INDEX IF NOT EXISTS idx_movie_cast_person_id ON movie_cast(person_id);

-- Table: directors
CREATE TABLE IF NOT EXISTS directors (
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    person_id VARCHAR(100) NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (movie_id, person_id)
);

CREATE INDEX IF NOT EXISTS idx_directors_person_id ON directors(person_id);
