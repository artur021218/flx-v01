-- AlterTable
ALTER TABLE "fl_assessment" ADD COLUMN     "description" TEXT,
ADD COLUMN     "maxAttempts" INTEGER NOT NULL DEFAULT 3;

-- AlterTable
ALTER TABLE "fl_dialogue" ADD COLUMN     "estimatedMinutes" INTEGER NOT NULL DEFAULT 3,
ADD COLUMN     "scenario" TEXT;

-- AlterTable
ALTER TABLE "fl_dialogue_line" ADD COLUMN     "audioUrl" TEXT,
ADD COLUMN     "notes" TEXT,
ADD COLUMN     "phonetic" TEXT;

-- AlterTable
ALTER TABLE "fl_exercise" ADD COLUMN     "difficulty" TEXT NOT NULL DEFAULT 'easy',
ADD COLUMN     "instructions" TEXT;

-- AlterTable
ALTER TABLE "fl_grammar" ADD COLUMN     "example" TEXT,
ADD COLUMN     "summary" TEXT;
