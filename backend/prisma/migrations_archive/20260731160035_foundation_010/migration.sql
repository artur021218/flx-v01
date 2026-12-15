/*
  Warnings:

  - A unique constraint covering the columns `[code]` on the table `fl_course` will be added. If there are existing duplicate values, this will fail.
  - A unique constraint covering the columns `[languageId,level,version]` on the table `fl_course` will be added. If there are existing duplicate values, this will fail.
  - Added the required column `code` to the `fl_course` table without a default value. This is not possible if the table is not empty.
  - Added the required column `languageId` to the `fl_course` table without a default value. This is not possible if the table is not empty.

*/
-- DropIndex
DROP INDEX "fl_course_level_key";

-- AlterTable
ALTER TABLE "fl_course" ADD COLUMN     "code" TEXT NOT NULL,
ADD COLUMN     "isDefault" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "languageId" TEXT NOT NULL,
ADD COLUMN     "version" INTEGER NOT NULL DEFAULT 1;

-- AlterTable
ALTER TABLE "fl_profile" ADD COLUMN     "current_course_id" TEXT,
ALTER COLUMN "time_zone" DROP NOT NULL,
ALTER COLUMN "time_zone" DROP DEFAULT;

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

-- CreateIndex
CREATE UNIQUE INDEX "fl_language_code_key" ON "fl_language"("code");

-- CreateIndex
CREATE UNIQUE INDEX "fl_course_code_key" ON "fl_course"("code");

-- CreateIndex
CREATE UNIQUE INDEX "fl_course_languageId_level_version_key" ON "fl_course"("languageId", "level", "version");

-- AddForeignKey
ALTER TABLE "fl_course" ADD CONSTRAINT "fl_course_languageId_fkey" FOREIGN KEY ("languageId") REFERENCES "fl_language"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_profile" ADD CONSTRAINT "fl_profile_current_course_id_fkey" FOREIGN KEY ("current_course_id") REFERENCES "fl_course"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_lesson_progress" ADD CONSTRAINT "fl_lesson_progress_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;
