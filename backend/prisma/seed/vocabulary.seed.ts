import {
  DifficultyLevel,
  PartOfSpeech,
  PrismaClient,
} from '@prisma/client';

export async function seedVocabulary(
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

  const words = [
    {
      order: 1,
      word: 'good',
      translation: 'bom',
      partOfSpeech: PartOfSpeech.ADJECTIVE,
      difficulty: DifficultyLevel.EASY,
      example: 'Good morning.',
    },
    {
      order: 2,
      word: 'morning',
      translation: 'manhã',
      partOfSpeech: PartOfSpeech.NOUN,
      difficulty: DifficultyLevel.EASY,
      example: 'Good morning.',
    },
    {
      order: 3,
      word: 'hello',
      translation: 'olá',
      partOfSpeech: PartOfSpeech.INTERJECTION,
      difficulty: DifficultyLevel.EASY,
      example: 'Hello, John!',
    },
    {
      order: 4,
      word: 'goodbye',
      translation: 'adeus',
      partOfSpeech: PartOfSpeech.INTERJECTION,
      difficulty: DifficultyLevel.EASY,
      example: 'Goodbye! See you tomorrow.',
    },
  ];

  for (const item of words) {
    await prisma.vocabulary.upsert({
      where: {
        lessonId_order: {
          lessonId: lesson.id,
          order: item.order,
        },
      },
      update: {},
      create: {
        lessonId: lesson.id,
        word: item.word,
        translation: item.translation,
        phonetic: null,
        partOfSpeech: item.partOfSpeech,
        difficulty: item.difficulty,
        example: item.example,
        order: item.order,
      },
    });
  }

  console.log('✅ Vocabulary seeded');
}