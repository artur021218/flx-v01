/**
 * POC Pronunciation — validação e2e do harness (sem engines reais).
 *
 * Verifica honestamente o fluxo HTTP do POC:
 *  1. /poc/pronunciation/phrases exige JWT e devolve as frases controladas;
 *  2. /poc/pronunciation/engines expõe estado configured do ambiente;
 *  3. /poc/pronunciation/assess com engine sem chave → 503 (NUNCA simula).
 *
 * Quando SPEECHACE_API_KEY/AZURE_* forem configuradas no ambiente, repetir
 * este flow com áudio real (speech-debug.wav) para o teste de engines.
 */
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import request from 'supertest';
import { AppModule } from '../src/app.module';

const TS = Date.now();
const EMAIL = `poc-pron-${TS}@test.flylang.dev`;
const PASSWORD = 'PocPron123!';

// Estado real do ambiente: quando as chaves Azure existem, o endpoint ASSESS
// chama a engine de verdade (custo). O e2e então só valida status esperado
// em cenário SEM chave (503) — preservando o ambiente pago para o teste ao
// vivo documentado em azure.pronunciation-engine.ts.
const azureConfigured =
  !!process.env.AZURE_SPEECH_KEY && !!process.env.AZURE_SPEECH_REGION;

describe('Pronunciation POC (e2e)', () => {
  let app: INestApplication;
  let http: ReturnType<typeof request>;
  let token: string;
  let accessToken: string;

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

    await http.post('/auth/register').send({
      email: EMAIL,
      password: PASSWORD,
      firstName: 'Poc',
      lastName: 'Pron',
      birthday: '2000-01-15',
      gender: 'female',
    });

    const login = await http.post('/auth/login').send({
      email: EMAIL,
      password: PASSWORD,
    });
    accessToken = login.body.accessToken as string;
  });

  afterAll(async () => {
    await app.close();
  });

  it('GET /poc/pronunciation/phrases exige JWT', async () => {
    const res = await http.get('/poc/pronunciation/phrases');
    expect(res.status).toBe(401);
  });

  it('GET /poc/pronunciation/phrases devolve as 10 frases controladas', async () => {
    const res = await http
      .get('/poc/pronunciation/phrases')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(res.status).toBe(200);
    expect(Array.isArray(res.body)).toBe(true);
    expect(res.body.length).toBe(10);
    expect(res.body[0].id).toBe('sports-01');
    expect(res.body[0].text).toBe('I play football on weekends.');
    expect(res.body[8].text).toBe('I go to the airport early in the morning.');
    expect(res.body.every((p: any) => p.text.trim().length > 0)).toBe(true);
    token = res.body[0] as string;
    void token;
  });

  it('GET /poc/pronunciation/engines reflete env real (configured)', async () => {
    const res = await http
      .get('/poc/pronunciation/engines')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(res.status).toBe(200);
    const engines = res.body as Array<{ id: string; configured: boolean }>;
    expect(engines.map((e) => e.id).sort()).toEqual(['azure', 'speechace']);
    expect(engines.every((e) => typeof e.configured === 'boolean')).toBe(true);
    const azure = engines.find((e) => e.id === 'azure');
    expect(azure?.configured).toBe(azureConfigured);
  });

  it('POST /poc/pronunciation/assess sem chave → 503 (nunca simula score)', async () => {
    // Com chave configurada, o pipeline real cobre o caminho de sucesso
    // (ver relatório do teste ao vivo) — este caso cobre o estado sem chave.
    if (azureConfigured) {
      return;
    }

    const res = await http
      .post('/poc/pronunciation/assess')
      .set('Authorization', `Bearer ${accessToken}`)
      .field('phraseId', 'sports-01')
      .field('variant', 'en-US')
      .field('engine', 'azure')
      .attach('audio', Buffer.from('RIFF-not-real-wav'), {
        filename: 'poc.wav',
        contentType: 'audio/wav',
      });

    // Sem AZURE_SPEECH_KEY/REGION o endpoint responde 503 explícito.
    // Quando as chaves existirem, este teste deve ser substituído por teste
    // real com áudio do aluno (speech-debug.wav) — nunca mockar score.
    expect(res.status).toBe(503);
    expect(String(res.body.message ?? '')).toContain('não configurada');
  });

  it('POST /poc/pronunciation/assess com DTO inválido → 400', async () => {
    const res = await http
      .post('/poc/pronunciation/assess')
      .set('Authorization', `Bearer ${accessToken}`)
      .field('phraseId', 'sports-01')
      .field('variant', 'xx-XX')
      .field('engine', 'unknown')
      .attach('audio', Buffer.from('RIFF-not-real-wav'), {
        filename: 'poc.wav',
        contentType: 'audio/wav',
      });
    expect(res.status).toBe(400);
  });
});
