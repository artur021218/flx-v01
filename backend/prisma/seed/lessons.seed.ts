import { PrismaClient } from '@prisma/client';

export async function seedLessons(prisma: PrismaClient) {
  const units = await prisma.unit.findMany({
    orderBy: {
      number: 'asc',
    },
  });

  for (const unit of units) {
    for (let number = 1; number <= 3; number++) {
      await prisma.lesson.upsert({
        where: {
          unitId_number: {
            unitId: unit.id,
            number,
          },
        },
        update: {},
        create: {
          unitId: unit.id,
          number,
          title: `Lesson ${number}`,
          description: `Lesson ${number}`,
          estimatedMinutes: 10,
          isPublished: true,
        },
      });
    }
  }

  console.log('✅ Lessons seeded');
}