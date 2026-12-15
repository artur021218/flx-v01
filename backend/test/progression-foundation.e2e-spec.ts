/**
 * FlyLang — Fundação da Progressão Pedagógica (e2e, contrato HTTP determinístico).
 *
 * Run: npx jest --config test/jest-e2e.json --testPathPattern progression-foundation --runInBand
 *
 * - GET  /learning/current-lesson → estado da jornada (READY / CONTENT_PENDING);
 * - POST /activity-session/for-lesson escolhe Activity APENAS da própria Lesson
 *   (lesson + isRequired + order + ActivityCompletion) e nunca outra;
 * - Lesson sem conteúdo → 409 LESSON_CONTENT_PENDING;
 * - sessão incompleta (abandonada) NÃO cria ActivityCompletion.
 *
 * A progressão completa (1/3 → 2/3 → 3/3 COMPLETED, COURSE_COMPLETED, avanço)
 * é coberta deterministicamente pelos testes unitários do ProgressionService.
 */
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/core/database/prisma';

const TS = Date.now();
const TEST_EMAIL = `progression-${TS}@test.flylang.dev`;
const TEST_PASSWORD = 'ProgressionTest123!';

describe('Fundação da Progressão Pedagógica (e2e contrato)', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let http: ReturnType<typeof request>;
  let accessToken: string;
  let lesson1Id: string;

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

    const register = await http.post('/auth/register').send({
      email: TEST_EMAIL,
      password: TEST_PASSWORD,
      firstName: 'Progression',
      lastName: 'Test',
      birthday: '2000-01-15',
      gender: 'female',
    });
    expect(register.status).toBe(201);

    const login = await http.post('/auth/login').send({
      email: TEST_EMAIL,
      password: TEST_PASSWORD,
    });
    expect(login.status).toBe(200);
    accessToken = login.body.accessToken;
  }, 60_000);

  afterAll(async () => {
    const user = await prisma.user.findUnique({ where: { email: TEST_EMAIL } });
    if (user) {
      await prisma.lessonProgress.deleteMany({ where: { userId: user.id } });
    }
    try {
      await prisma.user.deleteMany({ where: { email: TEST_EMAIL } });
    } catch { /* ignore */ }
    await app.close();
  }, 20_000);
it('current-lesson inicial: READY com 3 activities required na U1L1', async () => {
    const res = await http
      .get('/learning/current-lesson')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(res.status).toBe(200);
    expect(res.body.lessonId).toBeDefined();
    expect(res.body.state).toBe('READY');
    expect(res.body.journeyCompleted).toBe(false);
    expect(res.body.totalRequiredActivities).toBe(3);
    expect(res.body.remainingRequiredActivities).toBe(3);
    lesson1Id = res.body.lessonId;
  });

  it('for-lesson cria sessão APENAS com Activity da própria Lesson', async () => {
    const res = await http
      .post('/activity-session/for-lesson')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ lessonId: lesson1Id });
    expect(res.status).toBe(201);
    expect(res.body.sessionId).toBeDefined();
    expect(res.body.lessonId).toBe(lesson1Id);

    // A Activity pertence à lesson indicada (nunca de outra lesson).
    const activity = await prisma.activity.findUnique({
      where: { id: res.body.activityId },
    });
    expect(activity?.lessonId).toBe(lesson1Id);

    const totalRequired = await prisma.activity.count({
      where: { lessonId: lesson1Id, isRequired: true, isActive: true },
    });
    expect(totalRequired).toBe(3);
  });
it('Lesson sem conteúdo → 409 LESSON_CONTENT_PENDING (sem fallback)', async () => {
    // Next situación: primeira lesson do curso (ordem) ≠ U1L1 → sem conteúdo.
    const lesson = await prisma.lesson.findFirst({
      where: {
        id: { not: lesson1Id },
        unit: { courseId: (await prisma.lesson.findUnique({ where: { id: lesson1Id }, select: { unit: { select: { courseId: true } } } }))?.unit?.courseId },
      },
      orderBy: [{ unit: { number: 'asc' } }, { number: 'asc' }],
      select: { id: true },
    });
    expect(lesson?.id).toBeDefined();

    const res = await http
      .post('/activity-session/for-lesson')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ lessonId: lesson?.id });
    expect(res.status).toBe(409);
    expect(res.body.code).toBe('LESSON_CONTENT_PENDING');
  });

  it('sessão incompleta (abandonada) NÃO cria ActivityCompletion', async () => {
    const sessionRes = await http
      .post('/activity-session/for-lesson')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ lessonId: lesson1Id });
    expect(sessionRes.status).toBe(201);
    const sessionId = sessionRes.body.sessionId as string;
    const activityId = sessionRes.body.activityId as string;

    const runtime = await http
      .get(`/runtime/${sessionId}`)
      .set('Authorization', `Bearer ${accessToken}`);
    expect(runtime.status).toBe(200);
    const topics = runtime.body.topics as Array<{ id: string }>;

    // Apenas uma interação → IN_PROGRESS, sem conclusão.
    const attempt = await http
      .post(`/runtime/${sessionId}/attempt`)
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        sessionId,
        topicId: topics[0].id,
        transcript: 'I start one attempt and leave.',
        durationMs: 1500,
      });
    expect(attempt.status).toBe(201);
    expect(attempt.body.status).toBe('IN_PROGRESS');

    const u = await prisma.user.findUnique({ where: { email: TEST_EMAIL } });
    const completions = await prisma.activityCompletion.findMany({
      where: { userId: u?.id ?? '', activityId },
    });
    expect(completions).toHaveLength(0);
  });
});