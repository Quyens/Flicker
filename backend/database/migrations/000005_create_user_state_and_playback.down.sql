-- Migration 000005: Rollback User State
-- Down Migration

DROP TABLE IF EXISTS playback_progress CASCADE;
DROP TABLE IF EXISTS watch_history CASCADE;
DROP TABLE IF EXISTS watchlist CASCADE;
