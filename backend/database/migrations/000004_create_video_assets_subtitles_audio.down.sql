-- Migration 000004: Rollback Video Assets, Subtitles and Audio Tracks
-- Down Migration

DROP TABLE IF EXISTS audio_tracks CASCADE;
DROP TABLE IF EXISTS subtitles CASCADE;
DROP TABLE IF EXISTS video_assets CASCADE;
