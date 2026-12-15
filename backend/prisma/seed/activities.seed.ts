import { PrismaClient } from '@prisma/client';

/** Stable title used by test scripts to look up this seeded activity. */
export const SEED_ACTIVITY_TITLE = '[SEED] Greetings Speaking Practice';

export async function seedActivities(prisma: PrismaClient) {
  const course = await prisma.course.findUnique({ where: { code: 'EN_A1_GENERAL' } });
  if (!course) throw new Error('Course EN_A1_GENERAL not found.');

  const unit = await prisma.unit.findUnique({
    where: { courseId_number: { courseId: course.id, number: 1 } },
  });
  if (!unit) throw new Error('Unit 1 not found.');

  const lesson = await prisma.lesson.findUnique({
    where: { unitId_number: { unitId: unit.id, number: 1 } },
  });
  if (!lesson) throw new Error('Lesson 1 not found.');

  let activity = await prisma.activity.findFirst({
    where: { title: SEED_ACTIVITY_TITLE },
  });

  if (!activity) {
    activity = await prisma.activity.create({
      data: {
        courseId: course.id,
        unitId: unit.id,
        lessonId: lesson.id,
        order: 1,
        isRequired: true,
        title: SEED_ACTIVITY_TITLE,
        description: 'Practice greetings with short spoken prompts.',
        category: 'speaking',
        difficulty: 'easy',
        estimatedMinutes: 10,
        isActive: true,
      },
    });
  } else {
    activity = await prisma.activity.update({
      where: { id: activity.id },
      data: { order: 1, isRequired: true },
    });
  }

  const topics = [
    {
      sequence: 1,
      title: 'Topic 1 – Hello',
      prompt: 'Say: Hello, my name is...',
      estimatedSeconds: 15,
    },
    {
      sequence: 2,
      title: 'Topic 2 – Goodbye',
      prompt: 'Say: Goodbye, see you later!',
      estimatedSeconds: 15,
    },
  ];

  for (const t of topics) {
    await prisma.activityTopic.upsert({
      where: { activityId_sequence: { activityId: activity.id, sequence: t.sequence } },
      update: {},
      create: { activityId: activity.id, ...t },
    });
  }

  await seedSportsActivity(prisma);
  await seedBusinessActivity(prisma);

  console.log('✅ Activities seeded');
}

/** Stable title used by test scripts to look up the seeded sports activity. */
export const SPORTS_ACTIVITY_TITLE = 'Let us Talk Sports — Conversation Practice';

/** Stable title used by test scripts to look up the seeded business activity. */
export const BUSINESS_ACTIVITY_TITLE = 'Let us Talk Business — Conversation Practice';

async function seedSportsActivity(prisma: PrismaClient) {
  const course = await prisma.course.findUnique({ where: { code: 'EN_A1_GENERAL' } });
  if (!course) throw new Error('Course EN_A1_GENERAL not found.');

  const unit = await prisma.unit.findUnique({
    where: { courseId_number: { courseId: course.id, number: 1 } },
  });
  if (!unit) throw new Error('Unit 1 not found.');

  const lesson = await prisma.lesson.findUnique({
    where: { unitId_number: { unitId: unit.id, number: 1 } },
  });
  if (!lesson) throw new Error('Lesson 1 not found.');

  let activity = await prisma.activity.findFirst({
    where: { title: SPORTS_ACTIVITY_TITLE },
  });

  if (!activity) {
    activity = await prisma.activity.create({
      data: {
        courseId: course.id,
        unitId: unit.id,
        lessonId: lesson.id,
        order: 2,
        isRequired: true,
        title: SPORTS_ACTIVITY_TITLE,
        description:
          'Practice talking about favorite sports, teams and weekend activities.',
        category: 'speaking',
        difficulty: 'easy',
        estimatedMinutes: 12,
        isActive: true,
        contentDomain: 'sports',
      },
    });
  } else {
    activity = await prisma.activity.update({
      where: { id: activity.id },
      data: { order: 2, isRequired: true },
    });
  }

  const topics = [
    {
      sequence: 1,
      title: 'Your Favorite Sport',
      prompt: 'Say: My favorite sport is...',
      expectedAnswer: 'My favorite sport is soccer.',
      estimatedSeconds: 20,
    },
    {
      sequence: 2,
      title: 'Your Favorite Team',
      prompt: 'Say: My favorite team is...',
      expectedAnswer: 'My favorite team is ...',
      estimatedSeconds: 20,
    },
    {
      sequence: 3,
      title: 'Do You Watch Sports?',
      prompt: 'Say: I (don\'t) watch...',
      expectedAnswer: 'I watch soccer on weekends.',
      estimatedSeconds: 20,
    },
  ];

  for (const t of topics) {
    await prisma.activityTopic.upsert({
      where: { activityId_sequence: { activityId: activity.id, sequence: t.sequence } },
      update: {},
      create: { activityId: activity.id, ...t },
    });
  }

  console.log('✅ Sports activity seeded');
}

async function seedBusinessActivity(prisma: PrismaClient) {
  const course = await prisma.course.findUnique({ where: { code: 'EN_A1_GENERAL' } });
  if (!course) throw new Error('Course EN_A1_GENERAL not found.');

  const unit = await prisma.unit.findUnique({
    where: { courseId_number: { courseId: course.id, number: 1 } },
  });
  if (!unit) throw new Error('Unit 1 not found.');

  const lesson = await prisma.lesson.findUnique({
    where: { unitId_number: { unitId: unit.id, number: 1 } },
  });
  if (!lesson) throw new Error('Lesson 1 not found.');

  let activity = await prisma.activity.findFirst({
    where: { title: BUSINESS_ACTIVITY_TITLE },
  });

  if (!activity) {
    activity = await prisma.activity.create({
      data: {
        courseId: course.id,
        unitId: unit.id,
        lessonId: lesson.id,
        order: 3,
        isRequired: true,
        title: BUSINESS_ACTIVITY_TITLE,
        description:
          'Practice talking about your job, daily responsibilities and career goals.',
        category: 'speaking',
        difficulty: 'easy',
        estimatedMinutes: 12,
        isActive: true,
        contentDomain: 'business',
      },
    });
  } else {
    activity = await prisma.activity.update({
      where: { id: activity.id },
      data: { order: 3, isRequired: true },
    });
  }

  const topics = [
    {
      sequence: 1,
      title: 'Talking About Your Job',
      prompt: 'Say: I work as a...',
      expectedAnswer: 'I work as a product manager.',
      estimatedSeconds: 20,
    },
    {
      sequence: 2,
      title: 'Work Responsibilities',
      prompt: 'Say: My main responsibility is...',
      expectedAnswer: 'My main responsibility is leading the team.',
      estimatedSeconds: 20,
    },
    {
      sequence: 3,
      title: 'Career Goals',
      prompt: 'Say: My career goal is...',
      expectedAnswer: 'My career goal is to grow as a leader.',
      estimatedSeconds: 20,
    },
  ];

  for (const t of topics) {
    await prisma.activityTopic.upsert({
      where: { activityId_sequence: { activityId: activity.id, sequence: t.sequence } },
      update: {},
      create: { activityId: activity.id, ...t },
    });
  }

  console.log('✅ Business activity seeded');
}
