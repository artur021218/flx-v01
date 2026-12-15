import { PrismaClient } from '@prisma/client';

export async function seedGrammar(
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

  await prisma.grammar.upsert({
    where: {
      lessonId_order: {
        lessonId: lesson.id,
        order: 1,
      },
    },
    update: {},
    create: {
      lessonId: lesson.id,
      order: 1,
      title: 'Greetings',
      explanation:
        'Good morning is used as a greeting during the morning.',
      example: 'Good morning, John!',
      summary:
        'Use "Good morning" before noon when greeting someone.',
    },
  });

  console.log('✅ Grammar seeded');
}