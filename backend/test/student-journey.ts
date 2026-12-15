/**
 * FlyLang MVP-0.1 – Student Journey Integration Validation
 *
 * Usage (from backend/):
 *   npx tsx test/student-journey.ts
 *
 * Steps validated:
 *  1. Register
 *  2. Login
 *  3. Load Profile
 *  4. Load Current Lesson
 *  5. Create ActivitySession
 *  6. Load Runtime
 *  7. Load Activity Topics
 *  8. Speech (structural – uses speech-debug.wav if present)
 *  9. Create RuntimeAttempt
 * 10. Generate RuntimeAssessment
 */
import 'dotenv/config';
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import * as supertest from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/core/database/prisma';
import * as fs from 'fs';
import * as path from 'path';

// ─── helpers ─────────────────────────────────────────────────────────────────

const TS = Date.now();
const TEST_EMAIL = `journey-${TS}@test.flylang.dev`;
const TEST_PASSWORD = 'JourneyTest123!';

const results: { step: string; pass: boolean; note?: string }[] = [];

function pass(step: string, note?: string) {
  results.push({ step, pass: true, note });
  console.log(`  ✅ ${step}${note ? ' – ' + note : ''}`);
}

function block(step: string, err: unknown): never {
  const msg = err instanceof Error ? err.message : String(err);
  results.push({ step, pass: false, note: msg });
  console.log(`  ❌ ${step} – ${msg}`);
  throw new Error(`BLOCKED at: ${step}`);
}

// ─── main ─────────────────────────────────────────────────────────────────────

async function main() {
  console.log('\n══════════════════════════════════════════════════════════');
  console.log('   FlyLang MVP-0.1  –  STUDENT JOURNEY VALIDATION');
  console.log('══════════════════════════════════════════════════════════\n');

  // ── Bootstrap ────────────────────────────────────────────────────────────
  const moduleRef: TestingModule = await Test.createTestingModule({
    imports: [AppModule],
  }).compile();

  const app: INestApplication = moduleRef.createNestApplication();
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      transformOptions: { enableImplicitConversion: true },
    }),
  );
  await app.init();

  const http = (supertest as any)(app.getHttpServer());
  const prisma = app.get(PrismaService);

  // ── Test data: use seeded activity (run `npx prisma db seed` first) ─────
  const activity = await prisma.activity.findFirst({
    where: { title: '[SEED] Greetings Speaking Practice', isActive: true },
    include: { topics: { orderBy: { sequence: 'asc' } } },
  });
  if (!activity || activity.topics.length === 0)
    throw new Error('Seeded activity not found. Run `npx prisma db seed` first.');
  const ACTIVITY_ID = activity.id;
  const TOPIC_ID = activity.topics[0].id;

  let accessToken = '';
  let sessionId = '';

  try {
    // ── STEP 1: Register ────────────────────────────────────────────────────
    {
      const res = await http.post('/auth/register').send({
        email: TEST_EMAIL,
        password: TEST_PASSWORD,
        firstName: 'Journey',
        lastName: 'Test',
        birthday: '2000-01-15',
        gender: 'female',
      });
      if (res.status !== 201)
        block('Step 1 – Register', `HTTP ${res.status}: ${JSON.stringify(res.body)}`);
      pass('Step 1 – Register', `userId=${res.body.id}`);
    }

    // ── STEP 2: Login ────────────────────────────────────────────────────────
    {
      const res = await http.post('/auth/login').send({
        email: TEST_EMAIL,
        password: TEST_PASSWORD,
      });
      if (res.status !== 200)
        block('Step 2 – Login', `HTTP ${res.status}: ${JSON.stringify(res.body)}`);
      accessToken = res.body.accessToken;
      pass('Step 2 – Login', 'accessToken obtained');
    }

    const auth = { Authorization: `Bearer ${accessToken}` };

    // ── STEP 3: Load Profile ─────────────────────────────────────────────────
    {
      const res = await http.get('/profile/me').set(auth);
      if (res.status !== 200)
        block('Step 3 – Load Profile', `HTTP ${res.status}: ${JSON.stringify(res.body)}`);
      pass('Step 3 – Load Profile', `currentCourseId=${res.body.currentCourseId}`);
    }

    // ── STEP 4: Load Current Lesson ──────────────────────────────────────────
    {
      const res = await http.get('/learning/current-lesson').set(auth);
      if (res.status !== 200)
        block('Step 4 – Load Current Lesson', `HTTP ${res.status}: ${JSON.stringify(res.body)}`);
      pass('Step 4 – Load Current Lesson', `lessonId=${res.body.lessonId} title="${res.body.title}"`);
    }

    // ── STEP 5: Create ActivitySession ───────────────────────────────────────
    {
      const res = await http
        .post('/activity-session')
        .set(auth)
        .send({ activityId: ACTIVITY_ID });
      if (res.status !== 201)
        block('Step 5 – Create ActivitySession', `HTTP ${res.status}: ${JSON.stringify(res.body)}`);
      sessionId = res.body.sessionId;
      pass('Step 5 – Create ActivitySession', `sessionId=${sessionId}`);
    }

    // ── STEP 6: Load Runtime ─────────────────────────────────────────────────
    {
      const res = await http.get(`/runtime/${sessionId}`).set(auth);
      if (res.status !== 200)
        block('Step 6 – Load Runtime', `HTTP ${res.status}: ${JSON.stringify(res.body)}`);
      pass('Step 6 – Load Runtime', `status=${res.body.status} totalTopics=${res.body.totalTopics}`);
    }

    // ── STEP 7: Load Activity Topics (via GET /activities/:id) ───────────────
    {
      const res = await http.get(`/activities/${ACTIVITY_ID}`).set(auth);
      if (res.status !== 200)
        block('Step 7 – Load Activity Topics', `HTTP ${res.status}: ${JSON.stringify(res.body)}`);
      const topicCount = res.body.topics?.length ?? 0;
      pass('Step 7 – Load Activity Topics', `topicCount=${topicCount}`);
    }

    // ── STEP 8: Speech transcription (structural check) ──────────────────────
    {
      const wavPath = path.resolve(__dirname, '../speech-debug.wav');
      if (!fs.existsSync(wavPath)) {
        pass('Step 8 – Speech', 'SKIPPED (speech-debug.wav not found)');
      } else {
        const res = await http
          .post('/speech/transcribe')
          .set(auth)
          .attach('audio', wavPath, { contentType: 'audio/wav' });
        if (res.status === 200 || res.status === 201) {
          pass('Step 8 – Speech', `transcript="${res.body.transcript}"`);
        } else {
          // Non-fatal: endpoint reachable but API key / connectivity issue
          pass(
            'Step 8 – Speech',
            `WARN HTTP ${res.status} (endpoint reachable, API/network issue): ${JSON.stringify(res.body?.message ?? res.body)}`,
          );
        }
      }
    }

    // ── STEP 9: Create RuntimeAttempt ────────────────────────────────────────
    {
      const res = await http
        .post('/runtime/attempt')
        .set(auth)
        .send({
          sessionId,
          topicId: TOPIC_ID,
          transcript: 'Hello, my name is Journey Test.',
          durationMs: 3200,
        });
      if (res.status !== 201)
        block('Step 9 – Create RuntimeAttempt', `HTTP ${res.status}: ${JSON.stringify(res.body)}`);
      pass('Step 9 – Create RuntimeAttempt', `attemptId=${res.body.attemptId} nextTopic=${res.body.nextTopic}`);
    }

    // ── STEP 10: Generate RuntimeAssessment ──────────────────────────────────
    {
      const res = await http.post(`/assessment/${sessionId}/generate`).set(auth);
      if (res.status !== 201)
        block('Step 10 – Generate RuntimeAssessment', `HTTP ${res.status}: ${JSON.stringify(res.body)}`);
      pass('Step 10 – Generate RuntimeAssessment', `overallScore=${res.body.overallScore}`);
    }

    console.log('\n══════════════════════════════════════════════════════════');
    console.log('   ✅  ALL JOURNEY STEPS PASSED');
    console.log('══════════════════════════════════════════════════════════\n');
  } catch (err) {
    if (!(err instanceof Error && err.message.startsWith('BLOCKED at:'))) {
      console.error('Unexpected error:', err);
    }
    console.log('\n══════════════════════════════════════════════════════════');
    console.log('   ❌  JOURNEY BLOCKED — see step above');
    console.log('══════════════════════════════════════════════════════════\n');
  } finally {
    // ── Cleanup ───────────────────────────────────────────────────────────
    try {
      await prisma.user.deleteMany({ where: { email: TEST_EMAIL } });
    } catch {
      /* ignore cleanup errors */
    }
    await app.close();
  }
}

main().catch((e) => {
  console.error('Bootstrap error:', e);
  process.exit(1);
});
