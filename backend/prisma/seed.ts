import { PrismaClient } from '@prisma/client';
import { seedLanguages } from './seed/languages.seed';
import { seedVocabulary } from './seed/vocabulary.seed';
import { seedCourses } from './seed/courses.seed';
import { seedUnits } from './seed/units.seed';
import { seedLessons } from './seed/lessons.seed';
import { seedDialogues } from './seed/dialogues.seed';
import { seedGrammar } from './seed/grammar.seed';
import { seedExercises } from './seed/exercises.seed';
import { seedAssessments } from './seed/assessments.seed';
import { seedActivities } from './seed/activities.seed';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 FlyLang seed started...');

  await seedLanguages(prisma);
  await seedCourses(prisma);
  await seedUnits(prisma);
  await seedLessons(prisma);
  await seedDialogues(prisma);
  await seedVocabulary(prisma);
  await seedGrammar(prisma);
  await seedExercises(prisma);
  await seedAssessments(prisma);
  await seedActivities(prisma);

  console.log('✅ Seed finished.');
}

main()
  .then(async () => {
    await prisma.$disconnect();
  })
  .catch(async (error) => {
    console.error(error);
    await prisma.$disconnect();
    process.exit(1);
  });