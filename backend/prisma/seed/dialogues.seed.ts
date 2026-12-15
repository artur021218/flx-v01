import {
  DialogueScenario,
  PrismaClient,
  SpeakerRole,
} from '@prisma/client';

export async function seedDialogues(prisma: PrismaClient) {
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

  const dialogue = await prisma.dialogue.upsert({
    where: {
      lessonId_order: {
        lessonId: lesson.id,
        order: 1,
      },
    },
    update: {},
    create: {
      lessonId: lesson.id,
      title: 'Greetings',
      description: 'Basic greeting dialogue',
      scenario: DialogueScenario.GREETINGS,
      order: 1,
      estimatedMinutes: 3,
    },
  });

  const lines = [
    {
      order: 1,
      speaker: SpeakerRole.TEACHER,
      text: 'Good morning.',
      translation: 'Bom dia.',
    },
    {
      order: 2,
      speaker: SpeakerRole.STUDENT,
      text: 'Good morning!',
      translation: 'Bom dia!',
    },
  ];

  for (const line of lines) {
    await prisma.dialogueLine.upsert({
      where: {
        dialogueId_order: {
          dialogueId: dialogue.id,
          order: line.order,
        },
      },
      update: {},
      create: {
        dialogueId: dialogue.id,
        order: line.order,
        speaker: line.speaker,
        text: line.text,
        translation: line.translation,
      },
    });
  }

  console.log('✅ Dialogues seeded');
}