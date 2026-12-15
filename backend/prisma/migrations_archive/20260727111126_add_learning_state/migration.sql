-- CreateTable
CREATE TABLE "fl_learning_state" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "currentLevel" TEXT NOT NULL DEFAULT 'A1',
    "currentUnit" INTEGER NOT NULL DEFAULT 1,
    "currentLesson" INTEGER NOT NULL DEFAULT 1,
    "xp" INTEGER NOT NULL DEFAULT 0,
    "streak" INTEGER NOT NULL DEFAULT 0,
    "completedLessons" INTEGER NOT NULL DEFAULT 0,
    "lastLessonAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_learning_state_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "fl_learning_state_userId_key" ON "fl_learning_state"("userId");

-- AddForeignKey
ALTER TABLE "fl_learning_state" ADD CONSTRAINT "fl_learning_state_userId_fkey" FOREIGN KEY ("userId") REFERENCES "fl_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;
