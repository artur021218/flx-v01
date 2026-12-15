import { PrismaClient } from '@prisma/client';

export async function seedUnits(prisma: PrismaClient) {
  const course = await prisma.course.findUnique({
    where: {
      code: 'EN_A1_GENERAL',
    },
  });

  if (!course) {
    throw new Error('Course EN_A1_GENERAL not found.');
  }

  for (let number = 1; number <= 2; number++) {
    await prisma.unit.upsert({
      where: {
        courseId_number: {
          courseId: course.id,
          number,
        },
      },
      update: {},
      create: {
        courseId: course.id,
        number,
        title: `Unit ${number}`,
        description: `Unit ${number}`,
      },
    });
  }

  console.log('✅ Units seeded');
}