-- CreateTable
CREATE TABLE "fl_grammar_rule" (
    "id" TEXT NOT NULL,
    "lessonId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "explanation" TEXT NOT NULL,
    "structure" TEXT,
    "example" TEXT,
    "order" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_grammar_rule_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "fl_grammar_rule_lessonId_order_key" ON "fl_grammar_rule"("lessonId", "order");

-- AddForeignKey
ALTER TABLE "fl_grammar_rule" ADD CONSTRAINT "fl_grammar_rule_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "fl_lesson"("id") ON DELETE CASCADE ON UPDATE CASCADE;
