/*
  Warnings:

  - You are about to drop the column `audioUrl` on the `fl_vocabulary` table. All the data in the column will be lost.
  - Added the required column `updatedAt` to the `fl_vocabulary` table without a default value. This is not possible if the table is not empty.

*/
-- CreateEnum
CREATE TYPE "PartOfSpeech" AS ENUM ('NOUN', 'VERB', 'ADJECTIVE', 'ADVERB', 'PRONOUN', 'PREPOSITION', 'CONJUNCTION', 'INTERJECTION', 'PHRASE');

-- AlterTable
ALTER TABLE "fl_vocabulary" DROP COLUMN "audioUrl",
ADD COLUMN     "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
ADD COLUMN     "difficulty" "DifficultyLevel",
ADD COLUMN     "partOfSpeech" "PartOfSpeech",
ADD COLUMN     "updatedAt" TIMESTAMP(3) NOT NULL;
