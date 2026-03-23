-- Migration: Add refresh_token column to userSession table
-- This migration adds a refresh_token column to support per-session refresh tokens
-- allowing multiple devices to maintain independent sessions

-- Add refresh_token column to userSession table
ALTER TABLE "userSession" 
ADD COLUMN IF NOT EXISTS "refresh_token" VARCHAR(255) NULL;

-- Add comment to column
COMMENT ON COLUMN "userSession"."refresh_token" IS 'Hashed refresh token for this session, allowing multiple concurrent sessions per user';

