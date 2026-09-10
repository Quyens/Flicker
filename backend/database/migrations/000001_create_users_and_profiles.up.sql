-- Migration 000001: Create Users and Profiles Tables
-- Up Migration

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Table: users
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'pending_verification')),
    role VARCHAR(50) NOT NULL DEFAULT 'subscriber' CHECK (role IN ('subscriber', 'admin', 'content_manager')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ NULL
);

-- Unique index on active emails (ignoring soft-deleted)
CREATE UNIQUE INDEX IF NOT EXISTS uq_users_email_active ON users(email) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_users_status ON users(status);

-- Table: profiles
CREATE TABLE IF NOT EXISTS profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    avatar_url TEXT NULL,
    is_kids BOOLEAN NOT NULL DEFAULT FALSE,
    pin_code VARCHAR(100) NULL, -- Hashed 4-digit PIN
    language_code VARCHAR(10) NOT NULL DEFAULT 'vi',
    maturity_rating VARCHAR(10) NOT NULL DEFAULT 'R' CHECK (maturity_rating IN ('G', 'PG', 'PG-13', 'R', 'NC-17')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ NULL
);

CREATE INDEX IF NOT EXISTS idx_profiles_user_id ON profiles(user_id);
CREATE INDEX IF NOT EXISTS idx_profiles_is_kids ON profiles(is_kids);
