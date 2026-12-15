-- Foundation: pedagogical progression
-- Activity belongs to the learning path via a REAL FK to Lesson,
-- with ordering (`order`) and mandatory flag (`isRequired`).
-- New durable ActivityCompletion (user, activity) unique.
-- RuntimeAssessment.sessionId becomes unique (idempotency).

-- AlterTable
ALTER TABLE "fl_activity" ADD COLUMN     "isRequired" BOOLEAN NOT NULL DEFAULT true,
ADD COLUMN     "order" INTEGER NOT NULL DEFAULT 0;

-- ###################################################################
-- DATA BACKFILL (must run BEFORE the unique index on (lessonId, order))
-- ###################################################################
-- Assign a per-lesson sequential order to ANY pre-existing row that is
-- already linked to a lesson (idempotent for fresh environments: no rows).
UPDATE "fl_activity" SET "order" = t.rn
FROM (
  SELECT id, ROW_NUMBER() OVER (PARTITION BY "lessonId" ORDER BY "createdAt" ASC, "id" ASC) AS rn
  FROM "fl_activity"
  WHERE "lessonId" IS NOT NULL
) t
WHERE "fl_activity"."id" = t."id";

-- Kernel/committed MVP orderings for the three seeded L1 activities.
UPDATE "fl_activity" SET "order" = 1, "isRequired" = true WHERE "title" = '[SEED] Greetings Speaking Practice';
UPDATE "fl_activity" SET "order" = 2, "isRequired" = true WHERE "title" = 'Let us Talk Sports — Conversation Practice';
UPDATE "fl_activity" SET "order" = 3, "isRequired" = true WHERE "title" = 'Let us Talk Business — Conversation Practice';

-- Any remaining lesson-scoped activity without an explicit order gets its
-- per-lesson sequence number assigned (prevents unique-index collisions).
UPDATE "fl_activity" SET "order" = t.rn
FROM (
  SELECT id, ROW_NUMBER() OVER (PARTITION BY "lessonId" ORDER BY "createdAt" ASC, "id" ASC) AS rn
  FROM "fl_activity"
  WHERE "lessonId" IS NOT NULL
) t
WHERE "fl_activity"."id" = t."id"
  AND "fl_activity"."order" = 0;

-- DropIndex
DROP INDEX "fl_runtime_assessment_session_id_idx";

-- ##########################################################################
-- IDEMPOTENCY BACKFILL: de-duplicate fl_runtime_assessment BEFORE the
-- unique index exists (keep the earliest per session; feedback rows cascade).
-- ##########################################################################
DELETE FROM "fl_runtime_assessment" a
WHERE a."id" IN (
  SELECT "id" FROM (
    SELECT "id", ROW_NUMBER() OVER (PARTITION BY "session_id" ORDER BY "createdAt" ASC, "id" ASC) rn
    FROM "fl_runtime_assessment"
  ) ranked
  WHERE rn > 1
);

-- AlterTable (compat with schema: updated_at has no DB default in schema)
ALTER TABLE "fl_language_variant" ALTER COLUMN "updated_at" DROP DEFAULT;

-- CreateTable
CREATE TABLE "fl_activity_completion" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "activity_id" TEXT NOT NULL,
    "session_id" TEXT,
    "completed_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "fl_activity_completion_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "fl_activity_completion_user_id_idx" ON "fl_activity_completion"("user_id");

-- CreateIndex
CREATE INDEX "fl_activity_completion_activity_id_idx" ON "fl_activity_completion"("activity_id");

-- CreateIndex
CREATE INDEX "fl_activity_completion_session_id_idx" ON "fl_activity_completion"("session_id");

-- CreateIndex
CREATE UNIQUE INDEX "fl_activity_completion_user_id_activity_id_key" ON "fl_activity_completion"("user_id", "activity_id");

-- CreateIndex
CREATE INDEX "fl_activity_lessonId_idx" ON "fl_activity"("lessonId");

-- CreateIndex
CREATE INDEX "fl_activity_lessonId_order_idx" ON "fl_activity"("lessonId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "fl_activity_lessonId_order_key" ON "fl_activity"("lessonId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "fl_runtime_assessment_session_id_key" ON "fl_runtime_assessment"("session_id");

-- AddForeignKey
ALTER TABLE "fl_activity" ADD CONSTRAINT "fl_activity_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_activity_completion" ADD CONSTRAINT "fl_activity_completion_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "fl_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_activity_completion" ADD CONSTRAINT "fl_activity_completion_activity_id_fkey" FOREIGN KEY ("activity_id") REFERENCES "fl_activity"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_activity_completion" ADD CONSTRAINT "fl_activity_completion_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "fl_activity_session"("id") ON DELETE SET NULL ON UPDATE CASCADE;