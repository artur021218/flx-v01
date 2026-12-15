-- CreateEnum
CREATE TYPE "LessonStatus" AS ENUM ('NOT_STARTED', 'IN_PROGRESS', 'COMPLETED');

-- CreateEnum
CREATE TYPE "ExerciseType" AS ENUM ('MULTIPLE_CHOICE', 'FILL_BLANK', 'TRUE_FALSE', 'MATCHING', 'ORDERING', 'WRITING', 'SPEAKING', 'LISTENING');

-- CreateEnum
CREATE TYPE "DifficultyLevel" AS ENUM ('EASY', 'MEDIUM', 'HARD');

-- CreateEnum
CREATE TYPE "SpeakerRole" AS ENUM ('TEACHER', 'STUDENT', 'RECEPTIONIST', 'WAITER', 'CUSTOMER', 'CASHIER', 'FRIEND', 'POLICE_OFFICER', 'DOCTOR', 'NURSE', 'HOTEL_GUEST', 'FLIGHT_ATTENDANT', 'IMMIGRATION_OFFICER', 'SHOP_ASSISTANT', 'NARRATOR');

-- CreateEnum
CREATE TYPE "DialogueScenario" AS ENUM ('GREETINGS', 'INTRODUCTION', 'FAMILY', 'FRIENDS', 'SCHOOL', 'OFFICE', 'HOTEL', 'RESTAURANT', 'SHOPPING', 'SUPERMARKET', 'AIRPORT', 'TRAVEL', 'TAXI', 'BUS', 'TRAIN', 'PHONE_CALL', 'DOCTOR', 'EMERGENCY');

-- CreateEnum
CREATE TYPE "PartOfSpeech" AS ENUM ('NOUN', 'VERB', 'ADJECTIVE', 'ADVERB', 'PRONOUN', 'PREPOSITION', 'CONJUNCTION', 'INTERJECTION', 'PHRASE');

-- CreateTable
CREATE TABLE "fl_user" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "firstName" TEXT,
    "lastName" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "isEmailVerified" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_user_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_course" (
    "id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "languageId" TEXT NOT NULL,
    "level" TEXT NOT NULL,
    "version" INTEGER NOT NULL DEFAULT 1,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "isDefault" BOOLEAN NOT NULL DEFAULT false,
    "isPublished" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_course_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_unit" (
    "id" TEXT NOT NULL,
    "courseId" TEXT NOT NULL,
    "number" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_unit_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_lesson" (
    "id" TEXT NOT NULL,
    "unitId" TEXT NOT NULL,
    "number" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "estimatedMinutes" INTEGER NOT NULL DEFAULT 10,
    "isPublished" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_lesson_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_session" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "deviceId" TEXT,
    "deviceName" TEXT,
    "deviceType" TEXT,
    "platform" TEXT,
    "operatingSystem" TEXT,
    "browser" TEXT,
    "appVersion" TEXT,
    "ipAddress" TEXT,
    "country" TEXT,
    "region" TEXT,
    "city" TEXT,
    "lastSeenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revokedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_session_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_refresh_token" (
    "id" TEXT NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "revokedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "userId" TEXT NOT NULL,
    "sessionId" TEXT NOT NULL,

    CONSTRAINT "fl_refresh_token_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_profile" (
    "user_id" TEXT NOT NULL,
    "first_name" TEXT,
    "last_name" TEXT,
    "avatar_url" TEXT,
    "language" TEXT NOT NULL DEFAULT 'pt-PT',
    "native_language" TEXT,
    "target_language" TEXT,
    "goal" TEXT,
    "daily_minutes" INTEGER,
    "country" TEXT,
    "time_zone" TEXT,
    "onboarding_completed" BOOLEAN NOT NULL DEFAULT false,
    "current_course_id" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_profile_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "fl_language" (
    "id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "nativeName" TEXT NOT NULL,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_language_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_learning_profile" (
    "user_id" TEXT NOT NULL,
    "learning_style" TEXT,
    "interaction_style" TEXT,
    "difficulty_preference" TEXT DEFAULT 'balanced',
    "feedback_style" TEXT,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_learning_profile_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "fl_preferences" (
    "user_id" TEXT NOT NULL,
    "notifications_enabled" BOOLEAN NOT NULL DEFAULT true,
    "theme" TEXT NOT NULL DEFAULT 'system',
    "voice_speed" DOUBLE PRECISION NOT NULL DEFAULT 1.0,
    "microphone_enabled" BOOLEAN NOT NULL DEFAULT true,
    "speaker_enabled" BOOLEAN NOT NULL DEFAULT true,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_preferences_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "fl_learning_state" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "currentUnitNumber" INTEGER NOT NULL DEFAULT 1,
    "currentLessonNumber" INTEGER NOT NULL DEFAULT 1,
    "xp" INTEGER NOT NULL DEFAULT 0,
    "streak" INTEGER NOT NULL DEFAULT 0,
    "completedLessons" INTEGER NOT NULL DEFAULT 0,
    "lastLessonAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_learning_state_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_dialogue" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "order" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "estimatedMinutes" INTEGER NOT NULL DEFAULT 3,
    "scenario" "DialogueScenario",

    CONSTRAINT "fl_dialogue_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_dialogue_line" (
    "id" TEXT NOT NULL,
    "dialogueId" TEXT NOT NULL,
    "order" INTEGER NOT NULL,
    "text" TEXT NOT NULL,
    "translation" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "audioUrl" TEXT,
    "notes" TEXT,
    "phonetic" TEXT,
    "speaker" "SpeakerRole" NOT NULL,

    CONSTRAINT "fl_dialogue_line_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_grammar" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "explanation" TEXT NOT NULL,
    "order" INTEGER NOT NULL,
    "example" TEXT,
    "summary" TEXT,

    CONSTRAINT "fl_grammar_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_exercise" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "order" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "instruction" TEXT,
    "question" TEXT NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "type" TEXT NOT NULL,
    "difficulty" INTEGER NOT NULL DEFAULT 1,

    CONSTRAINT "fl_exercise_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_vocabulary" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "word" TEXT NOT NULL,
    "translation" TEXT NOT NULL,
    "order" INTEGER NOT NULL,
    "example" TEXT,
    "phonetic" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "difficulty" "DifficultyLevel",
    "partOfSpeech" "PartOfSpeech",
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_vocabulary_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_grammar_rule" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "explanation" TEXT NOT NULL,
    "structure" TEXT,
    "example" TEXT,
    "order" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_grammar_rule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_exercise_option" (
    "id" TEXT NOT NULL,
    "exerciseId" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "isCorrect" BOOLEAN NOT NULL DEFAULT false,
    "order" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "fl_exercise_option_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_assessment" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "passingScore" INTEGER NOT NULL DEFAULT 70,
    "description" TEXT,
    "maxAttempts" INTEGER NOT NULL DEFAULT 3,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "published" BOOLEAN NOT NULL DEFAULT false,
    "timeLimitSeconds" INTEGER,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_assessment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_lesson_progress" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "status" "LessonStatus" NOT NULL DEFAULT 'NOT_STARTED',
    "progress" INTEGER NOT NULL DEFAULT 0,
    "currentDialogue" INTEGER,
    "currentExercise" INTEGER,
    "startedAt" TIMESTAMP(3),
    "completedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_lesson_progress_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_activity" (
    "id" TEXT NOT NULL,
    "courseId" TEXT,
    "unitId" TEXT,
    "lessonId" TEXT,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "category" TEXT NOT NULL,
    "difficulty" TEXT NOT NULL,
    "estimatedMinutes" INTEGER NOT NULL DEFAULT 10,
    "thumbnail" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_activity_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_activity_skill" (
    "activityId" TEXT NOT NULL,
    "skillId" TEXT NOT NULL,
    "weight" DOUBLE PRECISION NOT NULL DEFAULT 1.0,

    CONSTRAINT "fl_activity_skill_pkey" PRIMARY KEY ("activityId","skillId")
);

-- CreateTable
CREATE TABLE "fl_activity_topic" (
    "id" TEXT NOT NULL,
    "activityId" TEXT NOT NULL,
    "sequence" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "prompt" TEXT,
    "expected_answer" TEXT,
    "audio_url" TEXT,
    "image_url" TEXT,
    "estimated_seconds" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "fl_activity_topic_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_activity_session" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "activity_id" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'CREATED',
    "current_topic" INTEGER,
    "runtime_position" TEXT,
    "last_topic" TEXT,
    "started_at" TIMESTAMP(3),
    "finished_at" TIMESTAMP(3),
    "duration_seconds" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_activity_session_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_runtime_attempt" (
    "id" TEXT NOT NULL,
    "session_id" TEXT NOT NULL,
    "topic_id" TEXT NOT NULL,
    "transcript" TEXT,
    "speech_provider" TEXT,
    "confidence" DOUBLE PRECISION,
    "duration" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "fl_runtime_attempt_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_runtime_state" (
    "session_id" TEXT NOT NULL,
    "currentTopic" INTEGER NOT NULL DEFAULT 1,
    "position" INTEGER NOT NULL DEFAULT 0,
    "completed_topics" INTEGER NOT NULL DEFAULT 0,
    "status" TEXT NOT NULL DEFAULT 'ACTIVE',
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_runtime_state_pkey" PRIMARY KEY ("session_id")
);

-- CreateTable
CREATE TABLE "fl_runtime_assessment" (
    "id" TEXT NOT NULL,
    "session_id" TEXT NOT NULL,
    "overall_score" DOUBLE PRECISION,
    "fluency_score" DOUBLE PRECISION,
    "pronunciation_score" DOUBLE PRECISION,
    "grammar_score" DOUBLE PRECISION,
    "vocabulary_score" DOUBLE PRECISION,
    "confidence_score" DOUBLE PRECISION,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "fl_runtime_assessment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_feedback" (
    "id" TEXT NOT NULL,
    "assessment_id" TEXT NOT NULL,
    "summary" TEXT,
    "strengths" JSONB DEFAULT '[]',
    "improvements" JSONB DEFAULT '[]',
    "recommendation" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "fl_feedback_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_competency_progress" (
    "user_id" TEXT NOT NULL,
    "competency_id" TEXT NOT NULL,
    "currentScore" DOUBLE PRECISION,
    "previous_score" DOUBLE PRECISION,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_competency_progress_pkey" PRIMARY KEY ("user_id","competency_id")
);

-- CreateTable
CREATE TABLE "fl_recommendation" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "activityId" TEXT,
    "priority" INTEGER NOT NULL DEFAULT 0,
    "reason" TEXT,
    "generated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMP(3),

    CONSTRAINT "fl_recommendation_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "fl_user_email_key" ON "fl_user"("email");

-- CreateIndex
CREATE UNIQUE INDEX "fl_course_code_key" ON "fl_course"("code");

-- CreateIndex
CREATE UNIQUE INDEX "fl_course_languageId_level_version_key" ON "fl_course"("languageId", "level", "version");

-- CreateIndex
CREATE UNIQUE INDEX "fl_unit_courseId_number_key" ON "fl_unit"("courseId", "number");

-- CreateIndex
CREATE UNIQUE INDEX "fl_lesson_unitId_number_key" ON "fl_lesson"("unitId", "number");

-- CreateIndex
CREATE INDEX "fl_session_userId_idx" ON "fl_session"("userId");

-- CreateIndex
CREATE INDEX "fl_session_deviceId_idx" ON "fl_session"("deviceId");

-- CreateIndex
CREATE UNIQUE INDEX "fl_refresh_token_tokenHash_key" ON "fl_refresh_token"("tokenHash");

-- CreateIndex
CREATE INDEX "fl_refresh_token_userId_idx" ON "fl_refresh_token"("userId");

-- CreateIndex
CREATE INDEX "fl_refresh_token_sessionId_idx" ON "fl_refresh_token"("sessionId");

-- CreateIndex
CREATE INDEX "fl_profile_onboarding_completed_idx" ON "fl_profile"("onboarding_completed");

-- CreateIndex
CREATE INDEX "fl_profile_language_idx" ON "fl_profile"("language");

-- CreateIndex
CREATE UNIQUE INDEX "fl_language_code_key" ON "fl_language"("code");

-- CreateIndex
CREATE UNIQUE INDEX "fl_learning_state_userId_key" ON "fl_learning_state"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "fl_dialogue_lessonId_order_key" ON "fl_dialogue"("lessonId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "fl_dialogue_line_dialogueId_order_key" ON "fl_dialogue_line"("dialogueId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "fl_grammar_lessonId_order_key" ON "fl_grammar"("lessonId", "order");

-- CreateIndex
CREATE INDEX "fl_exercise_lessonId_idx" ON "fl_exercise"("lessonId");

-- CreateIndex
CREATE UNIQUE INDEX "fl_vocabulary_lessonId_order_key" ON "fl_vocabulary"("lessonId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "fl_grammar_rule_lessonId_order_key" ON "fl_grammar_rule"("lessonId", "order");

-- CreateIndex
CREATE INDEX "fl_exercise_option_exerciseId_idx" ON "fl_exercise_option"("exerciseId");

-- CreateIndex
CREATE UNIQUE INDEX "fl_exercise_option_exerciseId_order_key" ON "fl_exercise_option"("exerciseId", "order");

-- CreateIndex
CREATE INDEX "fl_assessment_lessonId_idx" ON "fl_assessment"("lessonId");

-- CreateIndex
CREATE INDEX "fl_lesson_progress_userId_idx" ON "fl_lesson_progress"("userId");

-- CreateIndex
CREATE INDEX "fl_lesson_progress_lessonId_idx" ON "fl_lesson_progress"("lessonId");

-- CreateIndex
CREATE UNIQUE INDEX "fl_lesson_progress_userId_lessonId_key" ON "fl_lesson_progress"("userId", "lessonId");

-- CreateIndex
CREATE INDEX "fl_activity_category_idx" ON "fl_activity"("category");

-- CreateIndex
CREATE INDEX "fl_activity_difficulty_idx" ON "fl_activity"("difficulty");

-- CreateIndex
CREATE INDEX "fl_activity_isActive_idx" ON "fl_activity"("isActive");

-- CreateIndex
CREATE INDEX "fl_activity_topic_activityId_sequence_idx" ON "fl_activity_topic"("activityId", "sequence");

-- CreateIndex
CREATE UNIQUE INDEX "fl_activity_topic_activityId_sequence_key" ON "fl_activity_topic"("activityId", "sequence");

-- CreateIndex
CREATE INDEX "fl_activity_session_user_id_idx" ON "fl_activity_session"("user_id");

-- CreateIndex
CREATE INDEX "fl_activity_session_status_idx" ON "fl_activity_session"("status");

-- CreateIndex
CREATE INDEX "fl_runtime_attempt_session_id_idx" ON "fl_runtime_attempt"("session_id");

-- CreateIndex
CREATE INDEX "fl_runtime_attempt_topic_id_idx" ON "fl_runtime_attempt"("topic_id");

-- CreateIndex
CREATE INDEX "fl_runtime_assessment_session_id_idx" ON "fl_runtime_assessment"("session_id");

-- CreateIndex
CREATE UNIQUE INDEX "fl_feedback_assessment_id_key" ON "fl_feedback"("assessment_id");

-- CreateIndex
CREATE INDEX "fl_feedback_assessment_id_idx" ON "fl_feedback"("assessment_id");

-- CreateIndex
CREATE INDEX "fl_competency_progress_user_id_idx" ON "fl_competency_progress"("user_id");

-- CreateIndex
CREATE INDEX "fl_recommendation_user_id_idx" ON "fl_recommendation"("user_id");

-- CreateIndex
CREATE INDEX "fl_recommendation_priority_idx" ON "fl_recommendation"("priority");

-- CreateIndex
CREATE INDEX "fl_recommendation_expires_at_idx" ON "fl_recommendation"("expires_at");

-- AddForeignKey
ALTER TABLE "fl_course" ADD CONSTRAINT "fl_course_languageId_fkey" FOREIGN KEY ("languageId") REFERENCES "fl_language"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_unit" ADD CONSTRAINT "fl_unit_courseId_fkey" FOREIGN KEY ("courseId") REFERENCES "fl_course"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_lesson" ADD CONSTRAINT "fl_lesson_unitId_fkey" FOREIGN KEY ("unitId") REFERENCES "fl_unit"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_session" ADD CONSTRAINT "fl_session_userId_fkey" FOREIGN KEY ("userId") REFERENCES "fl_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_refresh_token" ADD CONSTRAINT "fl_refresh_token_sessionId_fkey" FOREIGN KEY ("sessionId") REFERENCES "fl_session"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_refresh_token" ADD CONSTRAINT "fl_refresh_token_userId_fkey" FOREIGN KEY ("userId") REFERENCES "fl_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_profile" ADD CONSTRAINT "fl_profile_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "fl_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_profile" ADD CONSTRAINT "fl_profile_current_course_id_fkey" FOREIGN KEY ("current_course_id") REFERENCES "fl_course"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_learning_profile" ADD CONSTRAINT "fl_learning_profile_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "fl_profile"("user_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_preferences" ADD CONSTRAINT "fl_preferences_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "fl_profile"("user_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_learning_state" ADD CONSTRAINT "fl_learning_state_userId_fkey" FOREIGN KEY ("userId") REFERENCES "fl_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_dialogue" ADD CONSTRAINT "fl_dialogue_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_dialogue_line" ADD CONSTRAINT "fl_dialogue_line_dialogueId_fkey" FOREIGN KEY ("dialogueId") REFERENCES "fl_dialogue"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_grammar" ADD CONSTRAINT "fl_grammar_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_exercise" ADD CONSTRAINT "fl_exercise_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_vocabulary" ADD CONSTRAINT "fl_vocabulary_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_grammar_rule" ADD CONSTRAINT "fl_grammar_rule_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_exercise_option" ADD CONSTRAINT "fl_exercise_option_exerciseId_fkey" FOREIGN KEY ("exerciseId") REFERENCES "fl_exercise"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_assessment" ADD CONSTRAINT "fl_assessment_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_lesson_progress" ADD CONSTRAINT "fl_lesson_progress_userId_fkey" FOREIGN KEY ("userId") REFERENCES "fl_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_lesson_progress" ADD CONSTRAINT "fl_lesson_progress_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_activity_skill" ADD CONSTRAINT "fl_activity_skill_activityId_fkey" FOREIGN KEY ("activityId") REFERENCES "fl_activity"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_activity_topic" ADD CONSTRAINT "fl_activity_topic_activityId_fkey" FOREIGN KEY ("activityId") REFERENCES "fl_activity"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_activity_session" ADD CONSTRAINT "fl_activity_session_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "fl_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_activity_session" ADD CONSTRAINT "fl_activity_session_activity_id_fkey" FOREIGN KEY ("activity_id") REFERENCES "fl_activity"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_runtime_attempt" ADD CONSTRAINT "fl_runtime_attempt_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "fl_activity_session"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_runtime_attempt" ADD CONSTRAINT "fl_runtime_attempt_topic_id_fkey" FOREIGN KEY ("topic_id") REFERENCES "fl_activity_topic"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_runtime_state" ADD CONSTRAINT "fl_runtime_state_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "fl_activity_session"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_runtime_assessment" ADD CONSTRAINT "fl_runtime_assessment_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "fl_activity_session"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_feedback" ADD CONSTRAINT "fl_feedback_assessment_id_fkey" FOREIGN KEY ("assessment_id") REFERENCES "fl_runtime_assessment"("id") ON DELETE CASCADE ON UPDATE CASCADE;
