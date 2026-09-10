-- Migration 000007: Create Notifications and Subscriptions Tables
-- Up Migration

-- Table: notifications
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL CHECK (type IN ('newMovie', 'newEpisode', 'watchlistRelease', 'continueWatchingReminder', 'system')),
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    target_movie_id VARCHAR(100) NULL REFERENCES movies(id) ON DELETE SET NULL,
    thumbnail_url TEXT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_profile_unread ON notifications(profile_id, is_read, created_at DESC);

-- Table: device_tokens (For Apple Push Notification service)
CREATE TABLE IF NOT EXISTS device_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    device_token VARCHAR(255) NOT NULL UNIQUE,
    platform VARCHAR(20) NOT NULL DEFAULT 'iOS' CHECK (platform IN ('iOS', 'iPadOS', 'tvOS')),
    app_version VARCHAR(20) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_device_tokens_profile_id ON device_tokens(profile_id);

-- Table: subscriptions (Apple StoreKit 2 integration)
CREATE TABLE IF NOT EXISTS subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    plan VARCHAR(50) NOT NULL DEFAULT 'free' CHECK (plan IN ('free', 'standard', 'premium')),
    status VARCHAR(50) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'expired', 'in_billing_retry', 'revoked')),
    apple_original_transaction_id VARCHAR(100) NULL UNIQUE,
    apple_latest_transaction_id VARCHAR(100) NULL,
    apple_product_id VARCHAR(100) NULL,
    current_period_start TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    current_period_end TIMESTAMPTZ NOT NULL,
    cancel_at_period_end BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_subscriptions_user_status ON subscriptions(user_id, status);
CREATE INDEX IF NOT EXISTS idx_subscriptions_apple_tx ON subscriptions(apple_original_transaction_id);
