import { PrismaClient } from '@prisma/client';

export async function seedAssessments(
  prisma: PrismaClient,
) {
  const course = await prisma.course.findUnique({
    where: {
  code: 'EN_A1_GENERAL',
},
  });

  if (!course) {
    throw new Error('Course EN_A1_GENERAL not found.');
  }

  const unit = await prisma.unit.findUnique({
    where: {
      courseId_number: {
        courseId: course.id,
        number: 1,
      },
    },
  });

  if (!unit) {
    throw new Error('Unit 1 not found.');
  }

  const lesson = await prisma.lesson.findUnique({
    where: {
      unitId_number: {
        unitId: unit.id,
        number: 1,
      },
    },
  });

  if (!lesson) {
    throw new Error('Lesson 1 not found.');
  }

  const assessment = await prisma.lessonAssessment.findFirst({
    where: {
      lessonId: lesson.id,
      title: 'Greetings Quiz',
    },
  });

  if (!assessment) {
    await prisma.lessonAssessment.create({
      data: {
        lessonId: lesson.id,
        title: 'Greetings Quiz',
        description: 'Assessment for Lesson 1 greetings.',
        passingScore: 70,
        maxAttempts: 3,
        published: true,
      },
    });
  }

  console.log('✅ Assessments seeded');
}