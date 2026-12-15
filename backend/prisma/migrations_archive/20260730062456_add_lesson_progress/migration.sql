/*
  Warnings:

  - A unique constraint covering the columns `[exerciseId,order]` on the table `fl_exercise_option` will be added. If there are existing duplicate values, this will fail.

*/
-- CreateEnum
CREATE TYPE "LessonStatus" AS ENUM ('NOT_STARTED', 'IN_PROGRESS', 'COMPLETED');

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

-- CreateIndex
CREATE INDEX "fl_lesson_progress_userId_idx" ON "fl_lesson_progress"("userId");

-- CreateIndex
CREATE INDEX "fl_lesson_progress_lessonId_idx" ON "fl_lesson_progress"("lessonId");

-- CreateIndex
CREATE UNIQUE INDEX "fl_lesson_progress_userId_lessonId_key" ON "fl_lesson_progress"("userId", "lessonId");

-- CreateIndex
CREATE UNIQUE INDEX "fl_exercise_option_exerciseId_order_key" ON "fl_exercise_option"("exerciseId", "order");

-- AddForeignKey
ALTER TABLE "fl_lesson_progress" ADD CONSTRAINT "fl_lesson_progress_userId_fkey" FOREIGN KEY ("userId") REFERENCES "fl_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
