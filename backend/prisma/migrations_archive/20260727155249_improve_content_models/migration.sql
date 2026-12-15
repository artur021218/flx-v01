/*
  Warnings:

  - The `scenario` column on the `fl_dialogue` table would be dropped and recreated. This will lead to data loss if there is data in the column.
  - The `difficulty` column on the `fl_exercise` table would be dropped and recreated. This will lead to data loss if there is data in the column.
  - Changed the type of `speaker` on the `fl_dialogue_line` table. No cast exists, the column would be dropped and recreated, which cannot be done if there is data, since the column is required.
  - Changed the type of `type` on the `fl_exercise` table. No cast exists, the column would be dropped and recreated, which cannot be done if there is data, since the column is required.

*/
-- CreateEnum
CREATE TYPE "ExerciseType" AS ENUM ('MULTIPLE_CHOICE', 'FILL_BLANK', 'TRUE_FALSE', 'MATCHING', 'ORDERING', 'WRITING', 'SPEAKING', 'LISTENING');

-- CreateEnum
CREATE TYPE "DifficultyLevel" AS ENUM ('EASY', 'MEDIUM', 'HARD');

-- CreateEnum
CREATE TYPE "SpeakerRole" AS ENUM ('TEACHER', 'STUDENT', 'NATIVE', 'CUSTOMER', 'WAITER', 'RECEPTIONIST', 'CASHIER', 'POLICE', 'NARRATOR');

-- CreateEnum
CREATE TYPE "DialogueScenario" AS ENUM ('GENERAL', 'GREETINGS', 'AIRPORT', 'HOTEL', 'RESTAURANT', 'SHOPPING', 'OFFICE', 'TRAVEL', 'SCHOOL');

-- AlterTable
ALTER TABLE "fl_dialogue" DROP COLUMN "scenario",
ADD COLUMN     "scenario" "DialogueScenario";

-- AlterTable
ALTER TABLE "fl_dialogue_line" DROP COLUMN "speaker",
ADD COLUMN     "speaker" "SpeakerRole" NOT NULL;

-- AlterTable
ALTER TABLE "fl_exercise" DROP COLUMN "type",
ADD COLUMN     "type" "ExerciseType" NOT NULL,
DROP COLUMN "difficulty",
ADD COLUMN     "difficulty" "DifficultyLevel" NOT NULL DEFAULT 'EASY';
