-- Migration 000006: Rollback Ratings and Reviews
-- Down Migration

DROP TABLE IF EXISTS review_likes CASCADE;
DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS ratings CASCADE;
