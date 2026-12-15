import {
  calculateActivityXp,
  computeCompetencyIndex,
  deriveAssessmentFromAttempts,
  RuntimeAssessmentService,
} from './assessment.service';

describe('RuntimeAssessmentService', () => {
  function makeAttempt(partial: Partial<any> = {}) {
    return {
      id: partial.id ?? 'attempt-1',
      sessionId: partial.sessionId ?? 'session-1',
      topicId: partial.topicId ?? 'topic-1',
      transcript:
        partial.transcript ??
        'I work with business clients and I present weekly updates.',
      speechProvider: partial.speechProvider ?? null,
      confidence: partial.confidence ?? 1,
      durationMs: partial.durationMs ?? 30000,
      startedAt: partial.startedAt ?? null,
      createdAt: partial.createdAt ?? new Date('2026-08-22T10:00:00.000Z'),
    };
  }

  function setup(options?: {
    attempts?: any[];
    existing?: any;
    competencyExisting?: Record<string, { currentScore: number | null }>;
    learningState?: { xp: number } | null;
  }) {
    const attempts = options?.attempts ?? [];
    const existing = options?.existing ?? null;
    const competencyExisting = options?.competencyExisting ?? {};
    const learningState = options?.learningState ?? { xp: 120 };

    const sessionRepo = {
      findById: jest.fn().mockResolvedValue({
        id: 'session-1',
        userId: 'user-1',
        activityId: 'activity-1',
        activity: {
          title: 'Business meeting',
          description: 'Talk about weekly business updates',
          topics: [{ title: 'meeting' }, { title: 'update' }],
        },
      }),
    };

    const assessmentCreate = jest
      .fn()
      .mockImplementation(({ data }) =>
        Promise.resolve({ id: 'assessment-1', ...data }),
      );
    const feedbackUpsert = jest.fn().mockResolvedValue({});
    const competencyUpsert = jest.fn().mockResolvedValue({});
    const learningCreate = jest.fn().mockResolvedValue({});
    const learningUpdate = jest.fn().mockResolvedValue({});

    const tx = {
      runtimeAssessment: {
        findFirst: jest
          .fn()
          .mockResolvedValueOnce(null)
          .mockResolvedValue(existing),
        create: assessmentCreate,
        findUniqueOrThrow: jest.fn().mockResolvedValue({
          id: 'assessment-1',
          sessionId: 'session-1',
          overallScore: 72,
          fluencyScore: 70,
          pronunciationScore: null,
          grammarScore: 68,
          vocabularyScore: 78,
          confidenceScore: null,
          feedback: {
            summary: 'ok',
            strengths: ['x'],
            improvements: ['y'],
            recommendation: 'z',
          },
        }),
      },
      feedback: {
        upsert: feedbackUpsert,
      },
      competencyProgress: {
        findUnique: jest
          .fn()
          .mockImplementation(({ where }) =>
            Promise.resolve(
              competencyExisting[where.userId_competencyId.competencyId] ??
                null,
            ),
          ),
        upsert: competencyUpsert,
      },
      learningState: {
        findUnique: jest.fn().mockResolvedValue(learningState),
        create: learningCreate,
        update: learningUpdate,
      },
    };

    const prisma = {
      runtimeAssessment: {
        findFirst: jest.fn().mockResolvedValue(existing),
      },
      runtimeAttempt: {
        findMany: jest.fn().mockResolvedValue(attempts),
      },
      $transaction: jest
        .fn()
        .mockImplementation(async (callback: any) => callback(tx)),
    };

    return {
      service: new RuntimeAssessmentService(sessionRepo as any, prisma as any),
      prisma,
      tx,
      assessmentCreate,
      feedbackUpsert,
      competencyUpsert,
      learningCreate,
      learningUpdate,
    };
  }

  it('Assessment sem attempts gera resultado explícito, sem scores falsos', () => {
    const result = deriveAssessmentFromAttempts([], {
      title: 'Business meeting',
      description: 'desc',
      topicTitles: ['meeting'],
    });

    expect(result.overallScore).toBeNull();
    expect(result.grammarScore).toBeNull();
    expect(result.vocabularyScore).toBeNull();
    expect(result.fluencyScore).toBeNull();
    expect(result.pronunciationScore).toBeNull();
    expect(result.confidenceScore).toBeNull();
    expect(result.feedback.summary).toMatch(/Nenhuma tentativa/);
    expect(result.activityXp).toBe(0);
  });

  it('Assessment com transcript real deriva grammar, vocabulary e fluency sem hardcode', () => {
    const result = deriveAssessmentFromAttempts(
      [
        makeAttempt({
          transcript:
            'I work with business clients. I present weekly updates and discuss project risks with my team.',
          durationMs: 45000,
        }),
        makeAttempt({
          id: 'attempt-2',
          topicId: 'topic-2',
          transcript:
            'We plan next quarter goals, review sales numbers, and prepare proposals for new partners.',
          durationMs: 35000,
          createdAt: new Date('2026-08-22T10:01:00.000Z'),
        }),
      ],
      {
        title: 'Business meeting',
        description: 'Talk about business updates',
        topicTitles: ['weekly updates', 'partners'],
      },
    );

    expect(result.grammarScore).not.toBeNull();
    expect(result.vocabularyScore).not.toBeNull();
    expect(result.fluencyScore).not.toBeNull();
    expect(result.grammarScore).not.toBe(88);
    expect(result.vocabularyScore).not.toBe(90);
    expect(result.fluencyScore).not.toBe(80);
    expect(result.pronunciationScore).toBeNull();
    expect(result.confidenceScore).toBeNull();
    expect(result.overallScore).toBeGreaterThanOrEqual(0);
    expect(result.overallScore).toBeLessThanOrEqual(100);
  });

  it('Overall usa só competências disponíveis', () => {
    const result = deriveAssessmentFromAttempts(
      [makeAttempt({ transcript: 'I work with clients.' })],
      {
        title: 'Business',
        description: 'desc',
        topicTitles: [],
      },
    );

    expect(result.pronunciationScore).toBeNull();
    expect(result.overallScore).not.toBeNull();
  });

  it('Feedback coerente não afirma pronúncia avaliada', () => {
    const result = deriveAssessmentFromAttempts([makeAttempt()], {
      title: 'Business',
      description: 'desc',
      topicTitles: [],
    });

    expect(result.feedback.improvements.join(' ')).toMatch(
      /Pronúncia ainda não foi medida/,
    );
  });

  it('Strengths/improvements citam os MESMOS scores do assessment (fonte única)', () => {
    const result = deriveAssessmentFromAttempts(
      [
        makeAttempt({
          transcript:
            'I work with business clients. I present weekly updates and discuss project risks with my team, so we plan next quarter goals together.',
          durationMs: 42000,
        }),
      ],
      {
        title: 'Business meeting',
        description: 'Talk about business updates',
        topicTitles: ['weekly updates', 'partners'],
      },
    );

    // Mapeia o label citado ao score correspondente do MESMO resultado.
    const scores: Record<string, number | null> = {
      gramática: result.grammarScore,
      vocabulário: result.vocabularyScore,
      fluência: result.fluencyScore,
    };

    const strengthMatch = result.feedback.strengths[0].match(
      /em (gramática|vocabulário|fluência) \((\d+)\/100\)/,
    );
    expect(strengthMatch).not.toBeNull();
    const label = strengthMatch![1];
    const cited = Number(strengthMatch![2]);
    const source = scores[label];

    // Regra: o número citado no feedback é exatamente a competência medida
    // (nunca um cálculo local divergente). Fluência exibida na tela de
    // Feedback deve ser o MESMO fluencyScore persistido na tela de Assessment.
    expect(source).not.toBeNull();
    expect(cited).toBe(source);

    // E é a maior competência presente (definição de "ponto forte").
    const present = Object.values(scores).filter(
      (score): score is number => score != null,
    );
    expect(cited).toBe(Math.max(...present));

    // Pronúncia jamais pode aparecer como strong/improvement numérico.
    expect(result.feedback.strengths.join(' ')).not.toMatch(
      /pronúncia \(\d+\/100\)/,
    );
    expect(result.feedback.improvements.join(' ')).not.toMatch(
      /pronúncia \(\d+\/100\)/,
    );
  });

  it('generate persiste assessment, feedback, competency progress e XP incremental', async () => {
    const {
      service,
      prisma,
      feedbackUpsert,
      competencyUpsert,
      learningUpdate,
    } = setup({
      attempts: [
        makeAttempt({
          transcript:
            'I work with business clients and present weekly reports to my team.',
        }),
      ],
      competencyExisting: {
        Vocabulary: { currentScore: 40 },
        Grammar: { currentScore: 50 },
        Speaking: { currentScore: 60 },
      },
      learningState: { xp: 200 },
    });

    await service.generate('session-1');

    expect(prisma.runtimeAttempt.findMany).toHaveBeenCalledTimes(1);
    expect(feedbackUpsert).toHaveBeenCalledTimes(1);
    expect(competencyUpsert).toHaveBeenCalledTimes(3);
    expect(learningUpdate).toHaveBeenCalledTimes(1);
    const learningPayload = learningUpdate.mock.calls[0][0];
    expect(learningPayload.data.xp).toBeGreaterThan(200);
  });

  it('preserva previousScore/currentScore no upsert', async () => {
    const { service, competencyUpsert } = setup({
      attempts: [makeAttempt()],
      competencyExisting: {
        Vocabulary: { currentScore: 33 },
        Grammar: { currentScore: 44 },
        Speaking: { currentScore: 55 },
      },
    });

    await service.generate('session-1');

    const vocabularyCall = competencyUpsert.mock.calls.find(
      ([args]: any[]) =>
        args.where.userId_competencyId.competencyId === 'Vocabulary',
    );
    expect(vocabularyCall[0].create.previousScore).toBe(33);
    expect(vocabularyCall[0].update.previousScore).toBe(33);
  });

  it('generate idempotente não duplica assessment nem XP', async () => {
    const existing = {
      id: 'assessment-1',
      sessionId: 'session-1',
      overallScore: 71,
      fluencyScore: 70,
      pronunciationScore: null,
      grammarScore: 69,
      vocabularyScore: 74,
      confidenceScore: null,
      feedback: null,
    };
    const { service, prisma } = setup({ existing });

    const first = await service.generate('session-1');
    const second = await service.generate('session-1');

    expect(first).toEqual(existing);
    expect(second).toEqual(existing);
    expect(prisma.runtimeAttempt.findMany).not.toHaveBeenCalled();
    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('concorrência: P2002 (unique sessionId) devolve o assessment vencedor', async () => {
    const winner = {
      id: 'assessment-1',
      sessionId: 'session-1',
      overallScore: 72,
      feedback: { summary: 'ok' },
    };
    const sessionRepo = {
      findById: jest.fn().mockResolvedValue({
        id: 'session-1',
        userId: 'user-1',
        activityId: 'activity-1',
        activity: { title: 't', description: 'd', topics: [{ title: 'x' }] },
      }),
    };
    const prisma = {
      runtimeAssessment: {
        findFirst: jest
          .fn()
          .mockResolvedValueOnce(null) // pré-checagem
          .mockResolvedValue(winner), // re-leitura pós-P2002
      },
      runtimeAttempt: {
        findMany: jest.fn().mockResolvedValue([]),
      },
      $transaction: jest.fn().mockImplementation(async (callback: any) => {
        const tx = {
          runtimeAssessment: {
            findFirst: jest.fn().mockResolvedValue(null),
            create: jest.fn().mockRejectedValue({ code: 'P2002' }),
          },
        };
        return callback(tx);
      }),
    };

    const service = new (RuntimeAssessmentService as any)(sessionRepo, prisma);
    const result = await service.generate('session-1');

    expect(prisma.$transaction).toHaveBeenCalledTimes(1);
    expect(result).toEqual(winner);
  });

  it('calculateActivityXp é incremental e determinístico', () => {
    expect(calculateActivityXp(null)).toBe(0);
    expect(calculateActivityXp(80)).toBe(50);
    expect(calculateActivityXp(80)).toBe(50);
  });

  describe('computeCompetencyIndex — regra fechada do índice geral (CLINE B)', () => {
    // Casos 1–7: [índice atual, resultado da sessão, índice geral esperado]
    const casos: Array<[number, number, number]> = [
      [60, 58, 60], // Caso 1 — piora
      [60, 20, 60], // Caso 2 — piora forte
      [60, 60, 60], // Caso 3 — igual
      [60, 61, 61], // Caso 4 — pequena evolução
      [60, 63, 62], // Caso 5 — evolução moderada
      [60, 80, 70], // Caso 6 — evolução forte
      [60, 100, 80], // Caso 7 — sessão excepcional
    ];

    it.each(casos)(
      'índice %i + sessão %i → índice %i',
      (atual, sessao, esperado) => {
        expect(computeCompetencyIndex(atual, sessao)).toBe(esperado);
      },
    );

    it('sem índice prévio (primeira prática) estabelece a base no resultado da sessão', () => {
      expect(computeCompetencyIndex(null, 53)).toBe(53);
    });

    it('aplica a regra por competência de forma independente (Caso 8)', () => {
      // Conversação (Speaking) 60 → sessão 72 → 66
      expect(computeCompetencyIndex(60, 72)).toBe(66);
      // Gramática 55 → sessão 50 → 55 (mantém)
      expect(computeCompetencyIndex(55, 50)).toBe(55);
      // Vocabulário 48 → sessão 65 → 57
      expect(computeCompetencyIndex(48, 65)).toBe(57);
    });

    it('sequência de sessões nunca diminui o índice geral (Caso 9)', () => {
      let index = 60;
      index = computeCompetencyIndex(index, 58); // 58 <= 60 → 60
      expect(index).toBe(60);
      index = computeCompetencyIndex(index, 63); // ceil((60+63)/2) → 62
      expect(index).toBe(62);
      index = computeCompetencyIndex(index, 55); // 55 <= 62 → 62
      expect(index).toBe(62);
      index = computeCompetencyIndex(index, 70); // ceil((62+70)/2) → 66
      expect(index).toBe(66);
    });
  });

  describe('persistCompetencyProgress — persistência do índice geral (CLINE B)', () => {
    function computation(overrides?: any) {
      return {
        overallScore: 70,
        fluencyScore: null,
        vocabularyScore: null,
        grammarScore: null,
        pronunciationScore: null,
        confidenceScore: null,
        feedback: {
          summary: 'ok',
          strengths: [],
          improvements: [],
          recommendation: 'z',
        },
        activityXp: 45,
        ...overrides,
      } as any;
    }

    function upsertPayload(
      competencyUpsert: jest.Mock,
      competencyId: string,
    ): { create: any; update: any } {
      const call = competencyUpsert.mock.calls.find(
        ([args]: any[]) =>
          args.where.userId_competencyId.competencyId === competencyId,
      );
      if (!call) throw new Error(`No upsert call for ${competencyId}`);
      return { create: call[0].create, update: call[0].update };
    }

    it('aplica a regra por competência de forma independente no upsert (Caso 8)', async () => {
      const { service, tx, competencyUpsert } = setup({
        competencyExisting: {
          Vocabulary: { currentScore: 48 },
          Grammar: { currentScore: 55 },
          Speaking: { currentScore: 60 },
        },
      });

      await (service as any).persistCompetencyProgress(
        tx,
        'user-1',
        computation({
          fluencyScore: 72, // Conversação
          vocabularyScore: 65, // Vocabulário
          grammarScore: 50, // Gramática
        }),
      );

      expect(
        upsertPayload(competencyUpsert, 'Speaking').update.currentScore,
      ).toBe(66);
      expect(
        upsertPayload(competencyUpsert, 'Vocabulary').update.currentScore,
      ).toBe(57);
      expect(
        upsertPayload(competencyUpsert, 'Grammar').update.currentScore,
      ).toBe(55);

      // previousScore preserva o índice anterior, currentScore é o novo índice.
      expect(
        upsertPayload(competencyUpsert, 'Speaking').update.previousScore,
      ).toBe(60);
      expect(
        upsertPayload(competencyUpsert, 'Vocabulary').update.previousScore,
      ).toBe(48);
      expect(
        upsertPayload(competencyUpsert, 'Grammar').update.previousScore,
      ).toBe(55);
    });

    it('sequência de sessões nunca diminui o índice persistido (Caso 9)', async () => {
      const existing = { Vocabulary: { currentScore: 60 } };
      const { service, tx, competencyUpsert } = setup({
        competencyExisting: existing,
      });

      const aplicarSessao = async (sessionVocabulary: number) => {
        await (service as any).persistCompetencyProgress(
          tx,
          'user-1',
          computation({
            vocabularyScore: sessionVocabulary,
          }),
        );
        const calls = competencyUpsert.mock.calls;
        const last = calls[calls.length - 1];
        existing.Vocabulary.currentScore = last[0].update.currentScore;
      };

      await aplicarSessao(58);
      expect(existing.Vocabulary.currentScore).toBe(60);
      await aplicarSessao(63);
      expect(existing.Vocabulary.currentScore).toBe(62);
      await aplicarSessao(55);
      expect(existing.Vocabulary.currentScore).toBe(62);
      await aplicarSessao(70);
      expect(existing.Vocabulary.currentScore).toBe(66);
    });

    it('primeira prática com outro índice inexistente cria o índice na sessão', async () => {
      const { service, tx, competencyUpsert } = setup({
        competencyExisting: {},
      });

      await (service as any).persistCompetencyProgress(
        tx,
        'user-1',
        computation({
          vocabularyScore: 53,
        }),
      );

      expect(
        upsertPayload(competencyUpsert, 'Vocabulary').create.currentScore,
      ).toBe(53);
      expect(
        upsertPayload(competencyUpsert, 'Vocabulary').create.previousScore,
      ).toBeNull();
    });
  });
});
