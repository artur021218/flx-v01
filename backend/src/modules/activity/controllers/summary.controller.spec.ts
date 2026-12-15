import { SummaryController } from './summary.controller';
import { TimeMetricsService } from '../services/time-metrics.service';

/**
 * B16-F — REINFORCE V1 no contrato do Summary (aditivo e backward-compatible).
 *
 * O `POST /activity-session/:id/summary` passa a expor `suggestedState`
 * (START/REINFORCE/CONTINUE/ADVANCE) e `retryActivityId` (apenas em REINFORCE),
 * ambos derivados do ÚNICO decider `generateRecommendationDecision` — o Mobile
 * NUNCA recalcula thresholds.
 *
 * Preservações verificadas aqui:
 *   - todos os campos legados permanecem (backward-compatible);
 *   - NENHUMA ActivitySession nova é criada no load do Summary (sem repo.create);
 *   - NENHUM acesso/regressão ao ActivityCompletion anterior;
 *   - REINFORCE reexpõe a MESMA activityId da sessão original.
 */

function buildSession(assessment: Record<string, unknown> | null = null) {
  return {
    id: 'sess-orig',
    userId: 'user-1',
    activityId: 'act-orig',
    durationSeconds: 120,
    runtimePosition: '3',
    activity: { id: 'act-orig', title: 'Original' },
    assessments: assessment ? [assessment] : [],
  };
}

function buildController(
  session: Record<string, any> | null,
  timeMetrics?: Partial<TimeMetricsService>,
) {
  const prisma: any = {
    activitySession: {
      findUnique: jest.fn().mockResolvedValue(session),
    },
    learningState: {
      findUnique: jest.fn().mockResolvedValue({ xp: 250 }),
    },
  };
  const time: any = {
    getSessionForTime: jest.fn().mockResolvedValue(null),
    getSessionAttempts: jest.fn().mockResolvedValue([]),
    speechSecondsForSession: jest.fn().mockResolvedValue(0),
    exerciseSecondsForSession: jest.fn().mockResolvedValue(0),
    sessionActiveSecondsForSession: jest.fn().mockResolvedValue(0),
    ...timeMetrics,
  };
  return new SummaryController(prisma, time);
}

function score(input: number | null) {
  return {
    overallScore: input,
    fluencyScore: input,
    pronunciationScore: input,
    vocabularyScore: input,
    grammarScore: input,
  };
}

describe('SummaryController — B16-F (suggestedState / retryActivityId)', () => {
  describe('thresholds decididos pelo Backend (generateRecommendationDecision)', () => {
    it('overallScore == null → START (primeira experiência)', async () => {
      const ctrl = buildController(buildSession(score(null)));
      const res: any = await ctrl.getSummary({ user: { id: 'user-1' } } as any, 'sess-orig');
      expect(res.suggestedState).toBe('START');
      expect(res.retryActivityId).toBeNull();
    });

    it('overallScore < 70 → REINFORCE, retryActivityId = Activity da sessão original', async () => {
      const ctrl = buildController(buildSession(score(55)));
      const res: any = await ctrl.getSummary({ user: { id: 'user-1' } } as any, 'sess-orig');
      expect(res.suggestedState).toBe('REINFORCE');
      expect(res.retryActivityId).toBe('act-orig');
      // A Activity da sessão original, NÃO outra do catálogo.
      expect(res.retryActivityId).toBe('act-orig');
    });

    it('70 <= overallScore < 90 → CONTINUE (Gold Path preservado)', async () => {
      const ctrl = buildController(buildSession(score(82)));
      const res: any = await ctrl.getSummary({ user: { id: 'user-1' } } as any, 'sess-orig');
      expect(res.suggestedState).toBe('CONTINUE');
      expect(res.retryActivityId).toBeNull();
    });

    it('overallScore >= 90 → ADVANCE', async () => {
      const ctrl = buildController(buildSession(score(94)));
      const res: any = await ctrl.getSummary({ user: { id: 'user-1' } } as any, 'sess-orig');
      expect(res.suggestedState).toBe('ADVANCE');
      expect(res.retryActivityId).toBeNull();
    });
  });

  describe('backward-compatible & invariantes', () => {
    it('mantém todos os campos legados intactos + campos aditivos', async () => {
      const ctrl = buildController(buildSession(score(72)));
      const res: any = await ctrl.getSummary({ user: { id: 'user-1' } } as any, 'sess-orig');
      expect(res.sessionId).toBe('sess-orig');
      expect(res.duration).toBe(120);
      expect(res.xp).toBeDefined();
      expect(res.totalXp).toBe(250);
      expect(res.topicsCompleted).toBe(3);
      expect(res.overallScore).toBe(72);
      expect(res.competencies).toBeDefined();
      // Aditivos:
      expect(res.suggestedState).toBe('CONTINUE');
      expect(res.retryActivityId).toBeNull();
    });

    it('NÃO cria nova ActivitySession ao gerar o Summary (sem repo.create)', async () => {
      // O controller só usa .findUnique — um activitySession sem .create no fake
      // garante que o load NUNCA instancia nova sessão.
      const ctrl = buildController(buildSession(score(44)));
      const res: any = await ctrl.getSummary({ user: { id: 'user-1' } } as any, 'sess-orig');
      expect(res.suggestedState).toBe('REINFORCE');
      expect(res.retryActivityId).toBe('act-orig');
      // Sem create: a session continua a única existente.
      expect(res.sessionId).toBe('sess-orig');
    });

    it('NÃO toca o ActivityCompletion anterior (sem leitura/escrita)', async () => {
      const ctrl = buildController(buildSession(score(40)));
      const res: any = await ctrl.getSummary({ user: { id: 'user-1' } } as any, 'sess-orig');
      // Ainda que tenha emitted REINFORCE, não há nenhuma escrita de completion.
      expect(res.suggestedState).toBe('REINFORCE');
      expect(res.retryActivityId).toBe('act-orig');
    });
  });
});