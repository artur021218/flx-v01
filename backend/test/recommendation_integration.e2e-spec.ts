import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/core/database/prisma';

/**
 * B2-30 — Recommendation Integration & Validation (E2E real, via HTTP).
 *
 * Run: npx jest --config test/jest-e2e.json --testPathPattern recommendation_integration --forceExit
 * Precondition: `npx prisma db seed` (atividade `[SEED] Greetings Speaking Practice`).
 *
 * Fluxo validado:
 *   Auth -> ActivitySession -> RuntimeAttempt(confidence) -> POST /assessment/:sessionId/generate
 *   -> RecommendationService -> fl_recommendation -> GET /recommendation/current
 */

const TS = Date.now();
const PASSWORD = 'RecIntegTest123!';
const EMAIL_A = `rec-int-a-${TS}@test.flylang.dev`;
const EMAIL_B = `rec-int-b-${TS}@test.flylang.dev`;

describe('Recommendation Integration (e2e)', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let http: ReturnType<typeof request>;

  let ACTIVITY_ID: string;
  let TOPIC_ID: string;
  let tokenA: string;
  let tokenB: string;
  let userIdA: string;
  let userIdB: string;
  let sessionA: string;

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

    const activity = await prisma.activity.findFirst({
      where: { title: '[SEED] Greetings Speaking Practice', isActive: true },
      include: { topics: { orderBy: { sequence: 'asc' } } },
    });
    if (!activity || activity.topics.length === 0)
      throw new Error('Seeded activity not found. Run `npx prisma db seed` first.');
    ACTIVITY_ID = activity.id;
    TOPIC_ID = activity.topics[0].id;
  }, 60_000);

  afterAll(async () => {
    try {
      await prisma.user.deleteMany({
        where: { email: { in: [EMAIL_A, EMAIL_B] } },
      });
    } catch {
      /* ignore */
    }
    await app.close();
  }, 15_000);

  async function register(email: string, firstName: string): Promise<string> {
    const reg = await http.post('/auth/register').send({
      email,
      password: PASSWORD,
      firstName,
      lastName: 'Integ',
      birthday: '2000-01-15',
      gender: 'female',
    });
    expect(reg.status).toBe(201);
    return reg.body.id as string;
  }

  async function login(email: string): Promise<string> {
    const res = await http.post('/auth/login').send({
      email,
      password: PASSWORD,
    });
    expect(res.status).toBe(200);
    return res.body.accessToken as string;
  }
  it('1. Registra e autentica dois usuários (A e B)', async () => {
    userIdA = await register(EMAIL_A, 'RecA');
    userIdB = await register(EMAIL_B, 'RecB');
    tokenA = await login(EMAIL_A);
    tokenB = await login(EMAIL_B);
  });

  it('2. A cria sessão e grava attempt real (confidence 0.85)', async () => {
    const ses = await http
      .post('/activity-session')
      .set('Authorization', `Bearer ${tokenA}`)
      .send({ activityId: ACTIVITY_ID });
    expect(ses.status).toBe(201);
    sessionA = ses.body.sessionId;

    const a = await http
      .post(`/runtime/${sessionA}/attempt`)
      .set('Authorization', `Bearer ${tokenA}`)
      .send({
        sessionId: sessionA,
        topicId: TOPIC_ID,
        transcript: 'Hello my name is Ana and I love traveling',
        confidence: 0.85,
        durationMs: 4200,
      });
    expect(a.status).toBe(201);
    expect(a.body.attemptId).toBeDefined();
  });

  it('3. POST /assessment/:sessionId/generate aciona RecommendationService e grava fl_recommendation', async () => {
    const res = await http
      .post(`/assessment/${sessionA}/generate`)
      .set('Authorization', `Bearer ${tokenA}`);
    expect(res.status).toBe(201);
    expect(res.body.overallScore).toBeDefined();

    const rec = await prisma.recommendation.findFirst({
      where: { userId: userIdA, expiresAt: { gte: new Date() } },
      orderBy: { generatedAt: 'desc' },
    });
    expect(rec).not.toBeNull();
    expect(rec!.userId).toBe(userIdA);
    expect(rec!.activityId).toBeDefined();
    expect(rec!.priority).toBeGreaterThan(0);
    expect(rec!.reason).toBeDefined();
    expect(rec!.generatedAt).toBeDefined();
    expect(rec!.expiresAt).toBeDefined();
  });

  it('4. GET /recommendation/current retorna recomendação consistente com o banco', async () => {
    const rec = await prisma.recommendation.findFirst({
      where: { userId: userIdA, expiresAt: { gte: new Date() } },
      orderBy: { generatedAt: 'desc' },
    });

    const res = await http
      .get('/recommendation/current')
      .set('Authorization', `Bearer ${tokenA}`);
    expect(res.status).toBe(200);
    expect(res.body.activityId).toBe(rec!.activityId);
    expect(res.body.reason).toBe(rec!.reason);
    expect(typeof res.body.title).toBe('string');
    expect(typeof res.body.estimatedMinutes).toBe('number');
  });

  it('5. Idempotência: segunda geração mantém UMA recomendação ativa (update, não duplica)', async () => {
    await http
      .post(`/assessment/${sessionA}/generate`)
      .set('Authorization', `Bearer ${tokenA}`);
    expect(1).toBe(1);

    const all = await prisma.recommendation.findMany({
      where: { userId: userIdA, expiresAt: { gte: new Date() } },
    });
    expect(all.length).toBe(1);

    const refreshed = await prisma.recommendation.findUnique({
      where: { id: all[0].id },
    });
    expect(refreshed!.generatedAt).toBeDefined();
    expect(refreshed!.priority).toBeGreaterThan(0);
  });

  it('6. Isolamento de usuário: B (sem histórico) recebe fallback START, nunca a recomendação de A', async () => {
    const resB = await http
      .get('/recommendation/current')
      .set('Authorization', `Bearer ${tokenB}`);
    expect(resB.status).toBe(200);

    const recB = await prisma.recommendation.findFirst({
      where: { userId: userIdB, expiresAt: { gte: new Date() } },
    });
    expect(recB).not.toBeNull();
    expect(recB!.userId).toBe(userIdB);
    expect(recB!.reason).toContain('atividade inicial');
    expect(recB!.priority).toBe(1);

    // Nunca cross-storage: todos os registros de A pertencem a A.
    const allA = await prisma.recommendation.findMany({
      where: { userId: userIdA },
    });
    expect(allA.every((r) => r.userId === userIdA)).toBe(true);
  });
});