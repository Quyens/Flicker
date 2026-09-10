-- Migration 000009: Drop Full-Text Search and Filtering Indexes
-- Down Migration

DROP INDEX IF EXISTS idx_movies_search_vector;
DROP INDEX IF EXISTS idx_people_search_vector;
DROP INDEX IF EXISTS idx_movies_country;
DROP INDEX IF EXISTS idx_movies_rating;
DROP INDEX IF EXISTS idx_movies_release_year_rating;
