-- Migration 000001: Rollback Users and Profiles
-- Down Migration

DROP TABLE IF EXISTS profiles CASCADE;
DROP TABLE IF EXISTS users CASCADE;
