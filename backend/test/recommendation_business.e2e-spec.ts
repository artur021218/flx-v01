import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/core/database/prisma';

/**
 * FLYLANG MVP-0.1 — Fallback temático & catalogo Business (E2E real via HTTP).
 *
 * Prova o flujo de onboarding completo do app contra el DB real:
 *   Auth -> /profile/onboarding (start + patch con interests)
 *   -> /recommendation/current (fallback START por content domain)
 *   -> /activities/:id -> topics (T2)
 *
 * Casos:
 *  A) interests=["Negócios"] -> Business Activity + topics Business
 *  B) interests=["Esportes"] -> Sports Activity
 *  C) interests=["Cultura"]  -> cria conteúdo sob demanda para Cultura (não Sports)
 *
 * Run: npx jest --config test/jest-e2e.json --testPathPattern recommendation_business --forceExit
 * Precondition: `npx prisma db seed`
 */

const TS = Date.now();
const PASSWORD = 'RecE2eTest123!';
const EMAILS = [
  `rec-biz-${TS}@test.flylang.dev`,
  `rec-spo-${TS}@test.flylang.dev`,
  `rec-cul-${TS}@test.flylang.dev`,
];

describe('Recommendation Business / Fallback temático (e2e)', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let http: ReturnType<typeof request>;

  const businessId = async () => {
    const a = await prisma.activity.findFirst({
      where: { title: 'Let us Talk Business — Conversation Practice' },
    });
    return a!.id;
  };
  const sportsId = async () => {
    const a = await prisma.activity.findFirst({
      where: { title: 'Let us Talk Sports — Conversation Practice' },
    });
    return a!.id;
  };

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
  });

  afterAll(async () => {
    try {
      await prisma.user.deleteMany({ where: { email: { in: EMAILS } } });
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
      lastName: 'E2e',
      birthday: '2000-01-15',
      gender: 'female',
    });
    expect(reg.status).toBe(201);
    return reg.body.id as string;
  }

  async function login(email: string): Promise<string> {
    const res = await http.post('/auth/login').send({ email, password: PASSWORD });
    expect(res.status).toBe(200);
    return res.body.accessToken as string;
  }

  async function completeOnboarding(token: string, interests: string[]) {
    const start = await http
      .post('/profile/onboarding/start')
      .set('Authorization', `Bearer ${token}`)
      .send({
        nativeLanguage: 'Português',
        targetLanguage: 'Inglês',
        goal: 'conversation',
        dailyMinutes: 10,
        timezone: 'Europe/Lisbon',
        country: 'BR',
      });
    expect(start.status).toBe(201);

    const done = await http
      .patch('/profile/onboarding')
      .set('Authorization', `Bearer ${token}`)
      .send({
        nativeLanguage: 'Português',
        targetLanguage: 'Inglês',
        goal: 'conversation',
        dailyMinutes: 10,
        timezone: 'Europe/Lisbon',
        country: 'BR',
        proficiencyLevel: 'Iniciante',
        interests,
        avatarUrl: 'avatar_f1.png',
        avatarBackgroundColor: '#FF2196F3',
      });
    expect(done.status).toBe(200);
  }

  /** Registra, autentica e completa onboarding via HTTP (flujo real do app). */
  async function setupUser(email: string, firstName: string, interests: string[]) {
    await register(email, firstName);
    const token = await login(email);
    await completeOnboarding(token, interests);
    return await login(email);
  }

  it('A. Conta Business: interests=["Negocios"] -> Recommendation -> Business Activity -> topics Business', async () => {
    const token = await setupUser(EMAILS[0], 'BizA', ['Negócios']);

    // Home -> Recommendation
    const rec = await http
      .get('/recommendation/current')
      .set('Authorization', `Bearer ${token}`);

    expect(rec.status).toBe(200);
    const bizId = await businessId();

    expect(rec.body.activityId).toBe(bizId);
    expect(rec.body.title).toBe('Let us Talk Business — Conversation Practice');
    expect(rec.body.estimatedMinutes).toBe(12);

    // T2 -> activity + topics
    const act = await http
      .get(`/activities/${bizId}`)
      .set('Authorization', `Bearer ${token}`);
    expect(act.status).toBe(200);
    expect(act.body.contentDomain).toBe('business');
    const titles = act.body.topics.map((t: any) => t.title);
    expect(titles).toEqual([
      'Talking About Your Job',
      'Work Responsibilities',
      'Career Goals',
    ]);
  });

  it('B. Conta Sports: interests=["Esportes"] -> Sports Activity', async () => {
    const token = await setupUser(EMAILS[1], 'SpoB', ['Esportes']);
    const rec = await http
      .get('/recommendation/current')
      .set('Authorization', `Bearer ${token}`);

    expect(rec.status).toBe(200);
    expect(rec.body.activityId).toBe(await sportsId());
    expect(rec.body.title).toBe('Let us Talk Sports — Conversation Practice');
  });

  it('C. Conta Cultura: interests=["Cultura"] -> cria conteúdo sob demanda (Let us Talk Culture)', async () => {
    const token = await setupUser(EMAILS[2], 'CulC', ['Cultura']);
    const rec = await http
      .get('/recommendation/current')
      .set('Authorization', `Bearer ${token}`);

    expect(rec.status).toBe(200);
    // NUNCA cai em Sports; a regra definitiva cria conteúdo do domínio escolhido.
    expect(rec.body.activityId).not.toBe(await sportsId());
    expect(rec.body.activityId).not.toBeNull();
    expect(rec.body.title).toBe('Let us Talk Culture — Conversation Practice');

    // T2 -> activity + topics do conteúdo criado sob demanda.
    const act = await http
      .get(`/activities/${rec.body.activityId}`)
      .set('Authorization', `Bearer ${token}`);
    expect(act.status).toBe(200);
    expect(act.body.contentDomain).toBe('culture');
  });
});