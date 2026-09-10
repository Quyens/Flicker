-- Migration 000003: Rollback Seasons and Episodes
-- Down Migration

DROP TABLE IF EXISTS episodes CASCADE;
DROP TABLE IF EXISTS seasons CASCADE;
