-- Migration 000004: Create Video Assets, Subtitles and Audio Tracks Tables
-- Up Migration

-- Table: video_assets
CREATE TABLE IF NOT EXISTS video_assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    movie_id VARCHAR(100) NULL REFERENCES movies(id) ON DELETE CASCADE,
    episode_id VARCHAR(100) NULL REFERENCES episodes(id) ON DELETE CASCADE,
    hls_manifest_url TEXT NOT NULL,
    dash_manifest_url TEXT NULL,
    master_source_url TEXT NULL,
    duration_seconds DOUBLE PRECISION NOT NULL CHECK (duration_seconds > 0),
    aspect_ratio VARCHAR(20) NOT NULL DEFAULT '16:9',
    max_resolution VARCHAR(20) NOT NULL DEFAULT '1080p' CHECK (max_resolution IN ('480p', '720p', '1080p', '4K')),
    hdr_format VARCHAR(20) NOT NULL DEFAULT 'SDR' CHECK (hdr_format IN ('SDR', 'HDR10', 'Dolby Vision')),
    drm_scheme VARCHAR(20) NOT NULL DEFAULT 'none' CHECK (drm_scheme IN ('none', 'fairplay', 'widevine')),
    fairplay_key_id VARCHAR(100) NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'ready' CHECK (status IN ('uploading', 'processing', 'ready', 'failed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_video_asset_target CHECK (
        (movie_id IS NOT NULL AND episode_id IS NULL) OR
        (movie_id IS NULL AND episode_id IS NOT NULL)
    )
);

CREATE INDEX IF NOT EXISTS idx_video_assets_movie_id ON video_assets(movie_id);
CREATE INDEX IF NOT EXISTS idx_video_assets_episode_id ON video_assets(episode_id);
CREATE INDEX IF NOT EXISTS idx_video_assets_status ON video_assets(status);

-- Table: subtitles
CREATE TABLE IF NOT EXISTS subtitles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    video_asset_id UUID NOT NULL REFERENCES video_assets(id) ON DELETE CASCADE,
    language_code VARCHAR(10) NOT NULL,
    label VARCHAR(100) NOT NULL,
    vtt_url TEXT NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    is_forced_narrative BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (video_asset_id, language_code, label)
);

CREATE INDEX IF NOT EXISTS idx_subtitles_video_asset_id ON subtitles(video_asset_id);

-- Table: audio_tracks
CREATE TABLE IF NOT EXISTS audio_tracks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    video_asset_id UUID NOT NULL REFERENCES video_assets(id) ON DELETE CASCADE,
    language_code VARCHAR(10) NOT NULL,
    label VARCHAR(100) NOT NULL,
    codec VARCHAR(50) NOT NULL DEFAULT 'aac' CHECK (codec IN ('aac', 'eac3', 'ac3', 'atmos')),
    channels VARCHAR(10) NOT NULL DEFAULT '5.1' CHECK (channels IN ('2.0', '5.1', '7.1', 'spatial')),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_audio_tracks_video_asset_id ON audio_tracks(video_asset_id);
