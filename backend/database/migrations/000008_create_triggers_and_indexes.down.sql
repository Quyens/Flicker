-- Migration 000008: Rollback Triggers and Functions
-- Down Migration

DROP TRIGGER IF EXISTS trg_after_rating_change ON ratings;
DROP FUNCTION IF EXISTS update_movie_rating_stats();

DROP TRIGGER IF EXISTS trg_subscriptions_updated_at ON subscriptions;
DROP TRIGGER IF EXISTS trg_reviews_updated_at ON reviews;
DROP TRIGGER IF EXISTS trg_ratings_updated_at ON ratings;
DROP TRIGGER IF EXISTS trg_video_assets_updated_at ON video_assets;
DROP TRIGGER IF EXISTS trg_people_updated_at ON people;
DROP TRIGGER IF EXISTS trg_movies_updated_at ON movies;
DROP TRIGGER IF EXISTS trg_profiles_updated_at ON profiles;
DROP TRIGGER IF EXISTS trg_users_updated_at ON users;

DROP FUNCTION IF EXISTS update_updated_at_column();
