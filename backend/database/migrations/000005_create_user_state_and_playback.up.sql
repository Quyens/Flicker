-- Migration 000005: Create User State (Watchlist, Watch History, Playback Progress)
-- Up Migration

-- Table: watchlist
CREATE TABLE IF NOT EXISTS watchlist (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    added_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (profile_id, movie_id)
);

CREATE INDEX IF NOT EXISTS idx_watchlist_profile_added ON watchlist(profile_id, added_at DESC);
CREATE INDEX IF NOT EXISTS idx_watchlist_movie_id ON watchlist(movie_id);

-- Table: watch_history
CREATE TABLE IF NOT EXISTS watch_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    episode_id VARCHAR(100) NULL REFERENCES episodes(id) ON DELETE CASCADE,
    last_position_seconds DOUBLE PRECISION NOT NULL DEFAULT 0.0 CHECK (last_position_seconds >= 0),
    total_duration_seconds DOUBLE PRECISION NOT NULL DEFAULT 0.0 CHECK (total_duration_seconds >= 0),
    completion_percentage DOUBLE PRECISION GENERATED ALWAYS AS (
        CASE 
            WHEN total_duration_seconds > 0 THEN LEAST(GREATEST(last_position_seconds / total_duration_seconds, 0.0), 1.0)
            ELSE 0.0
        END
    ) STORED,
    watched_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Unique index for upsert logic (treating null episode_id as distinct for movies)
CREATE UNIQUE INDEX IF NOT EXISTS uq_watch_history_profile_target ON watch_history(profile_id, movie_id, COALESCE(episode_id, 'movie'));
CREATE INDEX IF NOT EXISTS idx_watch_history_profile_recent ON watch_history(profile_id, watched_at DESC);

-- Table: playback_progress (For real-time Continue Watching sync)
CREATE TABLE IF NOT EXISTS playback_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    episode_id VARCHAR(100) NULL REFERENCES episodes(id) ON DELETE CASCADE,
    position_seconds DOUBLE PRECISION NOT NULL DEFAULT 0.0 CHECK (position_seconds >= 0),
    duration_seconds DOUBLE PRECISION NOT NULL DEFAULT 0.0 CHECK (duration_seconds >= 0),
    is_completed BOOLEAN NOT NULL DEFAULT FALSE,
    device_id VARCHAR(100) NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_playback_progress_target ON playback_progress(profile_id, movie_id, COALESCE(episode_id, 'movie'));

-- Partial index for high-speed Continue Watching query (< 95% completed and started >= 1%)
CREATE INDEX IF NOT EXISTS idx_continue_watching ON playback_progress(profile_id, updated_at DESC) 
WHERE is_completed = FALSE AND duration_seconds > 0 AND (position_seconds / duration_seconds) >= 0.01;
