-- Migration 000007: Rollback Notifications and Subscriptions
-- Down Migration

DROP TABLE IF EXISTS subscriptions CASCADE;
DROP TABLE IF EXISTS device_tokens CASCADE;
DROP TABLE IF EXISTS notifications CASCADE;
