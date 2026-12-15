-- CreateTable
CREATE TABLE "fl_dialogue" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "order" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_dialogue_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_dialogue_line" (
    "id" TEXT NOT NULL,
    "dialogueId" TEXT NOT NULL,
    "order" INTEGER NOT NULL,
    "speaker" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "translation" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "fl_dialogue_line_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_vocabulary" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "word" TEXT NOT NULL,
    "translation" TEXT NOT NULL,
    "order" INTEGER NOT NULL,

    CONSTRAINT "fl_vocabulary_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_grammar" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "explanation" TEXT NOT NULL,
    "order" INTEGER NOT NULL,

    CONSTRAINT "fl_grammar_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_exercise" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "content" JSONB NOT NULL,
    "order" INTEGER NOT NULL,

    CONSTRAINT "fl_exercise_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_assessment" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "passingScore" INTEGER NOT NULL DEFAULT 70,
    "order" INTEGER NOT NULL,

    CONSTRAINT "fl_assessment_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "fl_dialogue_lessonId_order_key" ON "fl_dialogue"("lessonId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "fl_dialogue_line_dialogueId_order_key" ON "fl_dialogue_line"("dialogueId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "fl_vocabulary_lessonId_order_key" ON "fl_vocabulary"("lessonId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "fl_grammar_lessonId_order_key" ON "fl_grammar"("lessonId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "fl_exercise_lessonId_order_key" ON "fl_exercise"("lessonId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "fl_assessment_lessonId_order_key" ON "fl_assessment"("lessonId", "order");

-- AddForeignKey
ALTER TABLE "fl_dialogue" ADD CONSTRAINT "fl_dialogue_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_dialogue_line" ADD CONSTRAINT "fl_dialogue_line_dialogueId_fkey" FOREIGN KEY ("dialogueId") REFERENCES "fl_dialogue"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_vocabulary" ADD CONSTRAINT "fl_vocabulary_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_grammar" ADD CONSTRAINT "fl_grammar_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_exercise" ADD CONSTRAINT "fl_exercise_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_assessment" ADD CONSTRAINT "fl_assessment_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;
