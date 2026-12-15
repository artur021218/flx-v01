import { PrismaClient } from '@prisma/client';

export async function seedCourses(prisma: PrismaClient) {
  const english = await prisma.language.findUnique({
    where: {
      code: 'en',
    },
  });

  if (!english) {
    throw new Error('Language EN not found.');
  }

  await prisma.course.upsert({
    where: {
      code: 'EN_A1_GENERAL',
    },
    update: {},
    create: {
      code: 'EN_A1_GENERAL',
      languageId: english.id,
      level: 'A1',
      title: 'English A1',
      description: 'General English - Beginner',
      version: 1,
      isDefault: true,
      isPublished: true,
    },
  });

  console.log('✅ Courses seeded');
}