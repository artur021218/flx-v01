import { PrismaClient } from '@prisma/client';

export async function seedExercises(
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

  let exercise = await prisma.exercise.findFirst({
    where: {
      lessonId: lesson.id,
      order: 1,
    },
  });

  if (!exercise) {
    exercise = await prisma.exercise.create({
      data: {
        lessonId: lesson.id,
        type: 'MULTIPLE_CHOICE',
        question: 'How do you greet someone in the morning?',
        instruction: 'Choose the correct answer.',
        order: 1,
        difficulty: 1,
      },
    });
  }

  const options = [
    {
      order: 1,
      text: 'Good morning.',
      isCorrect: true,
    },
    {
      order: 2,
      text: 'Good night.',
      isCorrect: false,
    },
    {
      order: 3,
      text: 'Goodbye.',
      isCorrect: false,
    },
    {
      order: 4,
      text: 'See you later.',
      isCorrect: false,
    },
  ];

  await prisma.exerciseOption.deleteMany({
    where: {
      exerciseId: exercise.id,
    },
  });

  await prisma.exerciseOption.createMany({
    data: options.map((option) => ({
      exerciseId: exercise.id,
      order: option.order,
      text: option.text,
      isCorrect: option.isCorrect,
    })),
  });

  console.log('✅ Exercises seeded');
}