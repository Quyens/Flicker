-- Migration 000003: Create Seasons and Episodes Tables
-- Up Migration

-- Table: seasons (For series content)
CREATE TABLE IF NOT EXISTS seasons (
    id VARCHAR(100) PRIMARY KEY,
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    season_number INT NOT NULL CHECK (season_number >= 1),
    title VARCHAR(255) NOT NULL,
    overview TEXT NOT NULL DEFAULT '',
    poster_url TEXT NULL,
    air_date DATE NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (movie_id, season_number)
);

CREATE INDEX IF NOT EXISTS idx_seasons_movie_id ON seasons(movie_id, season_number ASC);

-- Table: episodes
CREATE TABLE IF NOT EXISTS episodes (
    id VARCHAR(100) PRIMARY KEY,
    season_id VARCHAR(100) NOT NULL REFERENCES seasons(id) ON DELETE CASCADE,
    episode_number INT NOT NULL CHECK (episode_number >= 1),
    title VARCHAR(255) NOT NULL,
    overview TEXT NOT NULL DEFAULT '',
    runtime_minutes INT NULL CHECK (runtime_minutes >= 0),
    still_url TEXT NULL,
    air_date DATE NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (season_id, episode_number)
);

CREATE INDEX IF NOT EXISTS idx_episodes_season_id ON episodes(season_id, episode_number ASC);
