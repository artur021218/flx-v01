/*
  Warnings:

  - You are about to drop the column `currentLesson` on the `fl_learning_state` table. All the data in the column will be lost.
  - You are about to drop the column `currentLevel` on the `fl_learning_state` table. All the data in the column will be lost.
  - You are about to drop the column `currentUnit` on the `fl_learning_state` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "fl_learning_state" DROP COLUMN "currentLesson",
DROP COLUMN "currentLevel",
DROP COLUMN "currentUnit",
ADD COLUMN     "currentLessonNumber" INTEGER NOT NULL DEFAULT 1,
ADD COLUMN     "currentUnitNumber" INTEGER NOT NULL DEFAULT 1;
