-- Add onboarding columns to fl_profile
ALTER TABLE "fl_profile" ADD COLUMN IF NOT EXISTS "native_language" TEXT;
ALTER TABLE "fl_profile" ADD COLUMN IF NOT EXISTS "target_language" TEXT;
ALTER TABLE "fl_profile" ADD COLUMN IF NOT EXISTS "goal" TEXT;
ALTER TABLE "fl_profile" ADD COLUMN IF NOT EXISTS "daily_minutes" INTEGER;
ALTER TABLE "fl_profile" ADD COLUMN IF NOT EXISTS "country" TEXT;
ALTER TABLE "fl_profile" ADD COLUMN IF NOT EXISTS "onboarding_completed" BOOLEAN NOT NULL DEFAULT false;

-- Create fl_learning_profile table
CREATE TABLE IF NOT EXISTS "fl_learning_profile" (
    "user_id" TEXT NOT NULL,
    "learning_style" TEXT,
    "interaction_style" TEXT,
    "difficulty_preference" TEXT DEFAULT 'balanced',
    "feedback_style" TEXT,
    "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "fl_learning_profile_pkey" PRIMARY KEY ("user_id"),
    CONSTRAINT "fl_learning_profile_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "fl_profile"("user_id") ON DELETE CASCADE
);

-- Create fl_preferences table
CREATE TABLE IF NOT EXISTS "fl_preferences" (
    "user_id" TEXT NOT NULL,
    "notifications_enabled" BOOLEAN NOT NULL DEFAULT true,
    "theme" TEXT NOT NULL DEFAULT 'system',
    "voice_speed" DOUBLE PRECISION NOT NULL DEFAULT 1.0,
    "microphone_enabled" BOOLEAN NOT NULL DEFAULT true,
    "speaker_enabled" BOOLEAN NOT NULL DEFAULT true,
    "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "fl_preferences_pkey" PRIMARY KEY ("user_id"),
    CONSTRAINT "fl_preferences_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "fl_profile"("user_id") ON DELETE CASCADE
);

-- Create indexes
CREATE INDEX IF NOT EXISTS "fl_profile_onboarding_completed_idx" ON "fl_profile" ("onboarding_completed");
CREATE INDEX IF NOT EXISTS "fl_profile_language_idx" ON "fl_profile" ("language");