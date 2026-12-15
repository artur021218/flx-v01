const fs = require('fs');
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient({ log:['error'] });
(async () => {
  const users = await prisma.user.findMany({ select:{ id:true, email:true, createdAt:true, profile:{ select:{ userId:true, interests:true, goal:true, proficiencyLevel:true } } }, orderBy:{ createdAt:'asc' } });
  const activities = await prisma.activity.findMany({ where:{ isActive:true }, select:{ id:true, title:true, category:true, difficulty:true, estimatedMinutes:true, isActive:true, courseId:true, unitId:true, lessonId:true, createdAt:true, topics:{ select:{ id:true, sequence:true, title:true }, orderBy:{ sequence:'asc' } } }, orderBy:{ createdAt:'asc' } });
  const recs = await prisma.recommendation.findMany({ select:{ id:true, userId:true, activityId:true, priority:true, reason:true, expiresAt:true, generatedAt:true }, orderBy:[{ userId:'asc' }, { generatedAt:'asc' }] });
  const cols = await prisma.$queryRawUnsafe("SELECT column_name FROM information_schema.columns WHERE table_name = 'fl_activity' ORDER BY ordinal_position");
  fs.writeFileSync('tmp-readonly-audit-utf8.json', JSON.stringify({ users, activities, recs, activityColumns: cols.map(x => x.column_name) }, null, 2), 'utf8');
  await prisma.$disconnect();
})().catch(async (e) => { console.error(e); try { await prisma.$disconnect(); } catch {} process.exit(1); });
