-- Migration 000009: Create Full-Text Search and Filtering Indexes
-- Up Migration

-- 1. Full-Text Search GIN Indexes for high-speed keyword retrieval
CREATE INDEX IF NOT EXISTS idx_movies_search_vector ON movies USING GIN (to_tsvector('english', title || ' ' || coalesce(overview, '')));
CREATE INDEX IF NOT EXISTS idx_people_search_vector ON people USING GIN (to_tsvector('simple', name || ' ' || coalesce(original_name, '')));

-- 2. B-Tree Indexes for multi-criteria search filtering
CREATE INDEX IF NOT EXISTS idx_movies_country ON movies(country);
CREATE INDEX IF NOT EXISTS idx_movies_rating ON movies(rating);
CREATE INDEX IF NOT EXISTS idx_movies_release_year_rating ON movies(release_year, rating DESC);
