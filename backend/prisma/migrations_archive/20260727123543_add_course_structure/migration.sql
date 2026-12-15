-- CreateTable
CREATE TABLE "fl_course" (
    "id" TEXT NOT NULL,
    "level" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "isPublished" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_course_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_unit" (
    "id" TEXT NOT NULL,
    "courseId" TEXT NOT NULL,
    "number" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_unit_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_lesson" (
    "id" TEXT NOT NULL,
    "unitId" TEXT NOT NULL,
    "number" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "estimatedMinutes" INTEGER NOT NULL DEFAULT 10,
    "isPublished" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_lesson_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "fl_course_level_key" ON "fl_course"("level");

-- CreateIndex
CREATE UNIQUE INDEX "fl_unit_courseId_number_key" ON "fl_unit"("courseId", "number");

-- CreateIndex
CREATE UNIQUE INDEX "fl_lesson_unitId_number_key" ON "fl_lesson"("unitId", "number");

-- AddForeignKey
ALTER TABLE "fl_unit" ADD CONSTRAINT "fl_unit_courseId_fkey" FOREIGN KEY ("courseId") REFERENCES "fl_course"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_lesson" ADD CONSTRAINT "fl_lesson_unitId_fkey" FOREIGN KEY ("unitId") REFERENCES "fl_unit"("id") ON DELETE CASCADE ON UPDATE CASCADE;
