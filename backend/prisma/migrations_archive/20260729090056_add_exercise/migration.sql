/*
  Warnings:

  - You are about to drop the column `content` on the `fl_exercise` table. All the data in the column will be lost.
  - You are about to drop the column `instructions` on the `fl_exercise` table. All the data in the column will be lost.
  - You are about to drop the column `title` on the `fl_exercise` table. All the data in the column will be lost.
  - The `difficulty` column on the `fl_exercise` table would be dropped and recreated. This will lead to data loss if there is data in the column.
  - Added the required column `question` to the `fl_exercise` table without a default value. This is not possible if the table is not empty.
  - Added the required column `updatedAt` to the `fl_exercise` table without a default value. This is not possible if the table is not empty.
  - Changed the type of `type` on the `fl_exercise` table. No cast exists, the column would be dropped and recreated, which cannot be done if there is data, since the column is required.

*/
-- DropIndex
DROP INDEX "fl_exercise_lessonId_order_key";

-- AlterTable
ALTER TABLE "fl_exercise" DROP COLUMN "content",
DROP COLUMN "instructions",
DROP COLUMN "title",
ADD COLUMN     "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
ADD COLUMN     "instruction" TEXT,
ADD COLUMN     "question" TEXT NOT NULL,
ADD COLUMN     "updatedAt" TIMESTAMP(3) NOT NULL,
ALTER COLUMN "order" SET DEFAULT 0,
DROP COLUMN "type",
ADD COLUMN     "type" TEXT NOT NULL,
DROP COLUMN "difficulty",
ADD COLUMN     "difficulty" INTEGER NOT NULL DEFAULT 1;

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

-- CreateIndex
CREATE INDEX "fl_exercise_option_exerciseId_idx" ON "fl_exercise_option"("exerciseId");

-- CreateIndex
CREATE INDEX "fl_exercise_lessonId_idx" ON "fl_exercise"("lessonId");

-- AddForeignKey
ALTER TABLE "fl_exercise_option" ADD CONSTRAINT "fl_exercise_option_exerciseId_fkey" FOREIGN KEY ("exerciseId") REFERENCES "fl_exercise"("id") ON DELETE CASCADE ON UPDATE CASCADE;
