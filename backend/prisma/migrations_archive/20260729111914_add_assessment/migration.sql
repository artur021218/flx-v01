/*
  Warnings:

  - You are about to drop the column `order` on the `fl_assessment` table. All the data in the column will be lost.
  - Added the required column `updatedAt` to the `fl_assessment` table without a default value. This is not possible if the table is not empty.

*/
-- DropIndex
DROP INDEX "fl_assessment_lessonId_order_key";

-- AlterTable
ALTER TABLE "fl_assessment" DROP COLUMN "order",
ADD COLUMN     "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
ADD COLUMN     "published" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "timeLimitSeconds" INTEGER,
ADD COLUMN     "updatedAt" TIMESTAMP(3) NOT NULL;

-- CreateIndex
CREATE INDEX "fl_assessment_lessonId_idx" ON "fl_assessment"("lessonId");
