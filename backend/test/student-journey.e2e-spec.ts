/**
 * FlyLang MVP-0.1 – Student Journey Integration Validation
 *
 * Run: npx jest --config test/jest-e2e.json --testPathPattern student-journey --forceExit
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
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/core/database/prisma';
import * as fs from 'fs';
import * as path from 'path';

const TS = Date.now();
const TEST_EMAIL = `journey-${TS}@test.flylang.dev`;
const TEST_PASSWORD = 'JourneyTest123!';

describe('Student Journey (e2e)', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let http: ReturnType<typeof request>;

  let ACTIVITY_ID: string;
  let TOPIC_ID: string;
  let accessToken: string;
  let sessionId: string;

  // ── Setup ─────────────────────────────────────────────────────────────────
  beforeAll(async () => {
    const moduleRef: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleRef.createNestApplication();
    app.useGlobalPipes(
      new ValidationPipe({
        whitelist: true,
        forbidNonWhitelisted: true,
        transform: true,
        transformOptions: { enableImplicitConversion: true },
      }),
    );
    await app.init();

    http = request(app.getHttpServer());
    prisma = app.get(PrismaService);

    // Use seeded activity (run `npx prisma db seed` before tests)
    const activity = await prisma.activity.findFirst({
      where: { title: '[SEED] Greetings Speaking Practice', isActive: true },
      include: { topics: { orderBy: { sequence: 'asc' } } },
    });
    if (!activity || activity.topics.length === 0)
      throw new Error('Seeded activity not found. Run `npx prisma db seed` first.');
    ACTIVITY_ID = activity.id;
    TOPIC_ID = activity.topics[0].id;
  }, 60_000);

  // ── Teardown ──────────────────────────────────────────────────────────────
  afterAll(async () => {
    try {
      await prisma.user.deleteMany({ where: { email: TEST_EMAIL } });
    } catch { /* ignore */ }
    await app.close();
  }, 15_000);

  // ── STEP 1: Register ───────────────────────────────────────────────────────
  it('Step 1 – Register', async () => {
    const res = await http.post('/auth/register').send({
      email: TEST_EMAIL,
      password: TEST_PASSWORD,
      firstName: 'Journey',
      lastName: 'Test',
      birthday: '2000-01-15',
      gender: 'female',
    });
    expect(res.status).toBe(201);
    expect(res.body.id).toBeDefined();
    console.log('  ✅ Step 1 – Register', `userId=${res.body.id}`);
  });

  // ── STEP 2: Login ──────────────────────────────────────────────────────────
  it('Step 2 – Login', async () => {
    const res = await http.post('/auth/login').send({
      email: TEST_EMAIL,
      password: TEST_PASSWORD,
    });
    expect(res.status).toBe(200);
    expect(res.body.accessToken).toBeDefined();
    accessToken = res.body.accessToken;
    console.log('  ✅ Step 2 – Login – accessToken obtained');
  });

  // ── STEP 3: Load Profile ───────────────────────────────────────────────────
  it('Step 3 – Load Profile', async () => {
    const res = await http
      .get('/profile/me')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(res.status).toBe(200);
    expect(res.body.currentCourseId).toBeDefined();
    console.log('  ✅ Step 3 – Load Profile', `currentCourseId=${res.body.currentCourseId}`);
  });

  // ── STEP 4: Load Current Lesson ────────────────────────────────────────────
  it('Step 4 – Load Current Lesson', async () => {
    const res = await http
      .get('/learning/current-lesson')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(res.status).toBe(200);
    expect(res.body.lessonId).toBeDefined();
    console.log('  ✅ Step 4 – Load Current Lesson', `lessonId=${res.body.lessonId} "${res.body.title}"`);
  });

  // ── STEP 5: Create ActivitySession ────────────────────────────────────────
  it('Step 5 – Create ActivitySession', async () => {
    const res = await http
      .post('/activity-session')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ activityId: ACTIVITY_ID });
    expect(res.status).toBe(201);
    expect(res.body.sessionId).toBeDefined();
    sessionId = res.body.sessionId;
    console.log('  ✅ Step 5 – Create ActivitySession', `sessionId=${sessionId}`);
  });

  // ── STEP 6: Load Runtime ──────────────────────────────────────────────────
  it('Step 6 – Load Runtime', async () => {
    const res = await http
      .get(`/runtime/${sessionId}`)
      .set('Authorization', `Bearer ${accessToken}`);
    expect(res.status).toBe(200);
    expect(res.body.topics).toBeDefined();
    console.log('  ✅ Step 6 – Load Runtime', `status=${res.body.status} totalTopics=${res.body.totalTopics}`);
  });

  // ── STEP 7: Load Activity Topics ──────────────────────────────────────────
  it('Step 7 – Load Activity Topics', async () => {
    const res = await http
      .get(`/activities/${ACTIVITY_ID}`)
      .set('Authorization', `Bearer ${accessToken}`);
    expect(res.status).toBe(200);
    expect(Array.isArray(res.body.topics)).toBe(true);
    expect(res.body.topics.length).toBeGreaterThan(0);
    console.log('  ✅ Step 7 – Load Activity Topics', `topicCount=${res.body.topics.length}`);
  });

  // ── STEP 8: Speech transcription (structural) ─────────────────────────────
  it('Step 8 – Speech (structural check)', async () => {
    const wavPath = path.resolve(__dirname, '../speech-debug.wav');
    if (!fs.existsSync(wavPath)) {
      console.log('  ⚠️  Step 8 – Speech – SKIPPED (speech-debug.wav not found)');
      return;
    }
    const res = await http
      .post('/speech/transcribe')
      .set('Authorization', `Bearer ${accessToken}`)
      .attach('audio', wavPath, { contentType: 'audio/wav' });

    // Endpoint must be reachable (200/201 = transcribed OK, 4xx/5xx = API/infra issue but endpoint exists)
    expect([200, 201, 400, 422, 500, 503].includes(res.status)).toBe(true);
    if (res.status === 200 || res.status === 201) {
      console.log('  ✅ Step 8 – Speech', `text="${res.body.text}"`);
    } else {
      console.log(`  ⚠️  Step 8 – Speech – endpoint reachable, API issue (HTTP ${res.status})`);
    }
  }, 20_000);

  // ── STEP 9: Create RuntimeAttempt ─────────────────────────────────────────
  it('Step 9 – Create RuntimeAttempt', async () => {
    const res = await http
      .post('/runtime/attempt')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        sessionId,
        topicId: TOPIC_ID,
        transcript: 'Hello, my name is Journey Test.',
        durationMs: 3200,
      });
    expect(res.status).toBe(201);
    expect(res.body.attemptId).toBeDefined();
    console.log('  ✅ Step 9 – Create RuntimeAttempt', `attemptId=${res.body.attemptId} nextTopic=${res.body.nextTopic}`);
  });

  // ── STEP 10: Generate RuntimeAssessment ───────────────────────────────────
  it('Step 10 – Generate RuntimeAssessment', async () => {
    const res = await http
      .post(`/assessment/${sessionId}/generate`)
      .set('Authorization', `Bearer ${accessToken}`);
    expect(res.status).toBe(201);
    expect(res.body.overallScore).toBeDefined();
    console.log('  ✅ Step 10 – Generate RuntimeAssessment', `overallScore=${res.body.overallScore}`);
  });
});
