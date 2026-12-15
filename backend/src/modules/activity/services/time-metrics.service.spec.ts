import {
  TimeMetricsService,
  computeActiveWindows,
  deriveAttemptStart,
  sumActiveSeconds,
  buildSessionActivityPoints,
  IDLE_THRESHOLD_MS,
} from './time-metrics.service';

const T = (iso: string) => new Date(iso);

describe('TimeMetricsService — métricas de tempo (B11-A)', () => {
  describe('computeActiveWindows / sumActiveSeconds (regra de idle central)', () => {
    const threshold = IDLE_THRESHOLD_MS;

    it('sessão contínua: vários points próximos → 1 janela', () => {
      const points = [T('2026-08-25T14:58:00Z'), T('2026-08-25T14:59:00Z'), T('2026-08-25T15:01:00Z')];
      const windows = computeActiveWindows(points, threshold);
      expect(windows).toHaveLength(1);
      expect(windows[0].start.getTime()).toBe(T('2026-08-25T14:58:00Z').getTime());
      expect(windows[0].end.getTime()).toBe(T('2026-08-25T15:01:00Z').getTime());
    });

    it('abandono overnight NÃO vira uma única janela (não conta ~19h)', () => {
      const points = [T('2026-08-25T14:58:00Z'), T('2026-08-26T09:36:00Z')];
      const windows = computeActiveWindows(points, threshold);
      expect(windows.length).toBeGreaterThanOrEqual(1);
      // Ativo = soma dos intervalos internos de cada janela (≈0 aqui).
      expect(sumActiveSeconds(points, threshold)).not.toBeGreaterThan(60);
    });

    it('gap dentro do threshold → conta; gap acima → não conta', () => {
      // 14:00 a 14:10 (10min) + gap 1h + 15:10 a 15:20 (10min) => 1200s
      const points = [
        T('2026-08-25T14:00:00Z'), T('2026-08-25T14:10:00Z'),
        T('2026-08-25T15:10:00Z'), T('2026-08-25T15:20:00Z'),
      ];
      const windows = computeActiveWindows(points, threshold);
      expect(windows).toHaveLength(2);
      expect(sumActiveSeconds(points, threshold)).toBe(1200);
    });
  });

  describe('deriveAttemptStart (fallback seguro)', () => {
    it('usa startedAt real quando presente', () => {
      const attempt = { startedAt: T('2026-08-25T14:00:00Z'), createdAt: T('2026-08-25T14:01:00Z'), durationMs: 60000 };
      expect(deriveAttemptStart(attempt)!.getTime()).toBe(T('2026-08-25T14:00:00Z').getTime());
    });

    it('fallback: createdAt - durationMs quando startedAt null', () => {
      const attempt = { startedAt: null, createdAt: T('2026-08-25T14:01:00Z'), durationMs: 60000 };
      expect(deriveAttemptStart(attempt)!.getTime()).toBe(T('2026-08-25T14:00:00Z').getTime());
    });

    it('sem duração nem startedAt → null (não inventa timestamp)', () => {
      const attempt = { startedAt: null, createdAt: T('2026-08-25T14:01:00Z'), durationMs: 0 };
      expect(deriveAttemptStart(attempt)).toBeNull();
    });
  });

  describe('buildSessionActivityPoints', () => {
    it('inclui startedAt da sessão, starts/creates dos attempts e lastActiveAt', () => {
      const session = {
        id: 's1',
        startedAt: T('2026-08-25T14:00:00Z'),
        finishedAt: T('2026-08-25T14:20:00Z'),
        lastActiveAt: T('2026-08-25T14:19:00Z'),
      };
      const attempts = [
        { startedAt: T('2026-08-25T14:01:00Z'), createdAt: T('2026-08-25T14:02:00Z'), durationMs: 30000 },
        { startedAt: null, createdAt: T('2026-08-25T14:10:00Z'), durationMs: 30000 },
      ];
      const points = buildSessionActivityPoints(session, attempts);
      expect(points.length).toBe(6);
    });
  });
describe('TimeMetricsService (com prisma fake)', () => {
    function buildService(overrides: Partial<Record<string, any>> = {}) {
      const prisma: any = {
        runtimeAttempt: {
          findMany: jest.fn().mockResolvedValue([]),
        },
        activitySession: {
          findUnique: jest.fn().mockResolvedValue(null),
          findMany: jest.fn().mockResolvedValue([]),
        },
        ...overrides,
      };
      return new TimeMetricsService(prisma);
    }

    it('speechSecondsForSession soma durationMs / 1000 (múltiplos attempts)', async () => {
      const service = buildService({
        runtimeAttempt: {
          findMany: jest.fn().mockResolvedValue([
            { durationMs: 30000 },
            { durationMs: 30000 },
            { durationMs: 30000 },
          ]),
        },
      });
      expect(await service.speechSecondsForSession('s1')).toBe(90);
    });

    it('speechSecondsForSession ignora nulls', async () => {
      const service = buildService({
        runtimeAttempt: {
          findMany: jest.fn().mockResolvedValue([{ durationMs: 30000 }, { durationMs: null }]),
        },
      });
      expect(await service.speechSecondsForSession('s1')).toBe(30);
    });

    it('getDayMetrics: sessão normal não infla', async () => {
      const service = buildService({
        activitySession: {
          findMany: jest.fn().mockResolvedValue([
            {
              id: 's1',
              startedAt: T('2026-08-26T09:00:00Z'),
              finishedAt: T('2026-08-26T09:10:00Z'),
              lastActiveAt: T('2026-08-26T09:10:00Z'),
              attempts: [
                { startedAt: T('2026-08-26T09:01:00Z'), createdAt: T('2026-08-26T09:02:00Z'), durationMs: 60000 },
                { startedAt: T('2026-08-26T09:03:00Z'), createdAt: T('2026-08-26T09:04:00Z'), durationMs: 60000 },
              ],
            },
          ]),
        },
      });
      const day = await service.getDayMetrics('u1', T('2026-08-26T00:00:00Z'));
      expect(day.speechSeconds).toBe(120);
      expect(day.exerciseSeconds).toBeLessThan(700);
      expect(day.sessionActiveSeconds).toBeLessThan(700);
    });

    it('getDayMetrics: sessão abandonada overnight não conta idle', async () => {
      const service = buildService({
        activitySession: {
          findMany: jest.fn().mockResolvedValue([
            {
              id: 's1',
              startedAt: T('2026-08-25T14:58:00Z'),
              finishedAt: T('2026-08-26T09:36:00Z'),
              lastActiveAt: T('2026-08-25T15:03:00Z'),
              attempts: [
                { startedAt: T('2026-08-25T15:00:00Z'), createdAt: T('2026-08-25T15:01:00Z'), durationMs: 30000 },
                { startedAt: T('2026-08-25T15:02:00Z'), createdAt: T('2026-08-25T15:03:00Z'), durationMs: 30000 },
              ],
            },
          ]),
        },
      });
      const day = await service.getDayMetrics('u1', T('2026-08-26T00:00:00Z'));
      // A sessão terminou 09:36 (dia 26). Janelas ativas: 14:58→15:03 (~5min).
      // O gap até 09:36 é >> threshold → não soma ~19h.
      expect(day.sessionActiveSeconds).not.toBeGreaterThan(30 * 60);
      expect(day.exerciseSeconds).not.toBeGreaterThan(30 * 60);
    });
  });
});