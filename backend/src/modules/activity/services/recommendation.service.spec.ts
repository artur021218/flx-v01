import {
  generateRecommendationDecision,
  findWeakestSkill,
  eligibleRecommendationActivityWhere,
  RecommendationService,
} from './recommendation.service';
import { normalizeInterest } from '../utils/interest-normalizer';

/**
 * B2-20 — Recommendation Generator determinístico (Assessment -> fl_recommendation).
 *
 * Caso 1: score baixo (< 70)  -> REINFORCE
 * Caso 2: score médio (70-89) -> CONTINUE
 * Caso 3: score alto (>= 90)  -> ADVANCE
 * Caso 4: sem histórico       -> START (fallback determinístico) + idempotência
 */

describe('RecommendationGenerator B2-20 decision (puro)', () => {
  it('Caso 1: score < 70 -> REINFORCE com skill mais fraca', () => {
    const decision = generateRecommendationDecision({
      overallScore: 55,
      fluencyScore: 60,
      vocabularyScore: 30,
      grammarScore: null,
      pronunciationScore: 70,
    });
    expect(decision.type).toBe('REINFORCE');
    expect(decision.reason).toContain('Vocabulário');
    expect(decision.priority).toBe(3);
  });

  it('Caso 2: score 70-89 -> CONTINUE (próxima atividade)', () => {
    const decision = generateRecommendationDecision({
      overallScore: 82,
      fluencyScore: 85,
      vocabularyScore: 80,
      grammarScore: 78,
      pronunciationScore: 86,
    });
    expect(decision.type).toBe('CONTINUE');
    expect(decision.reason).toContain('Siga para a próxima atividade');
    expect(decision.priority).toBe(2);
  });

  it('Caso 3: score >= 90 -> ADVANCE (próximo módulo)', () => {
    const decision = generateRecommendationDecision({
      overallScore: 95,
    });
    expect(decision.type).toBe('ADVANCE');
    expect(decision.reason).toContain('Avance para o próximo módulo');
    expect(decision.priority).toBe(4);
  });

  it('Caso 4: score null/usuário novo -> START (fallback determinístico)', () => {
    const decision = generateRecommendationDecision({});
    expect(decision.type).toBe('START');
    expect(decision.reason).toContain('atividade inicial');
    expect(decision.priority).toBe(1);
  });

  it('findWeakestSkill: retorna habilidade com menor score não-nulo', () => {
    expect(
      findWeakestSkill({
        fluencyScore: 80,
        pronunciationScore: 55,
        vocabularyScore: null,
        grammarScore: 70,
      }),
    ).toBe('Pronúncia');
    expect(findWeakestSkill({})).toBe('a habilidade mais fraca');
  });

  it('elegibilidade de fallback exclui conteúdo seed/técnico', () => {
    expect(eligibleRecommendationActivityWhere()).toEqual({
      isActive: true,
      title: {
        not: {
          startsWith: '[SEED]',
        },
      },
    });
  });
});

describe('RecommendationService B2-20 persistência', () => {
  function setup({ existing }: { existing?: any } = {}) {
    const prisma: any = {
      runtimeAssessment: {
        findFirst: jest.fn().mockResolvedValue({
          overallScore: 45,
          fluencyScore: 60,
          vocabularyScore: 40,
          pronunciationScore: 50,
          grammarScore: null,
        }),
      },
      activitySession: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'session-1',
          activityId: 'activity-1',
        }),
      },
      activity: {
        findFirst: jest.fn().mockResolvedValue(null),
        findUnique: jest.fn().mockResolvedValue(null),
      },
      recommendation: {
        findFirst: jest.fn().mockResolvedValue(existing),
        create: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: 'rec-1', ...args.data }),
        ),
        update: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: existing.id, ...args.data }),
        ),
      },
    };
    return {
      prisma,
      service: new RecommendationService(prisma as any),
    };
  }

  it('persiste linha ativa quando não existe (status ativo = expiresAt futuro)', async () => {
    const { prisma, service } = setup();

    const rec = await service.generate('user-1', 'session-1');

    expect(rec).toMatchObject({
      userId: 'user-1',
      activityId: 'activity-1', // REINFORCE repete atividade da sessão
      priority: 3,
    });
    expect(rec.expiresAt!.getTime()).toBeGreaterThan(Date.now());
    expect(prisma.recommendation.create).toHaveBeenCalledTimes(1);
  });

  it('idempotente: atualiza a linha existente em vez de duplicar', async () => {
    const existing = {
      id: 'rec-1',
      userId: 'user-1',
      activityId: 'activity-old',
      priority: 1,
      reason: 'old',
      generatedAt: new Date(),
      expiresAt: new Date(Date.now() + 86_400_000),
    };

    const { prisma, service } = setup({ existing });

    await service.generate('user-1', 'session-1');
    await service.generate('user-1', 'session-1');

    expect(prisma.recommendation.create).not.toHaveBeenCalled();
    expect(prisma.recommendation.update).toHaveBeenCalledTimes(2);
    expect(prisma.recommendation.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ reason: expect.stringContaining('Refaça') }),
      }),
    );
  });

  it('getCurrent: sem linha, gera fallback START — nunca retorna vazio', async () => {
    const prisma = {
      profile: {
        findUnique: jest.fn().mockResolvedValue({ interests: null }),
      },
      recommendation: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: 'rec-fallback', ...args.data, expiresAt: new Date(Date.now() + 86_400_000) }),
        ),
      },
      activity: {
        findFirst: jest.fn().mockResolvedValue({ id: 'activity-init', title: 'Primeiros Passos' }),
        findUnique: jest.fn().mockResolvedValue({ id: 'activity-init', title: 'Primeiros Passos', estimatedMinutes: 10 }),
      },
    };
    const service = new RecommendationService(prisma as any);

    const current = await service.getCurrent('user-2');

    expect(current.activityId).toBe('activity-init');
    expect(current.title).toBe('Primeiros Passos');
    expect(current.reason).toContain('atividade inicial');
    expect(prisma.recommendation.create).toHaveBeenCalledTimes(1);
  });
});

describe('RecommendationService seleção por content domain + fallback temático', () => {
  const SPORTS = { id: 'sports-a', contentDomain: 'sports', title: 'Talk Sports' };
  const BUSINESS = { id: 'biz-a', contentDomain: 'business', title: 'Talk Business' };
  const GENERIC = { id: 'generic-a', contentDomain: null, title: 'Generic Activity' };

  /** Mock reflete o catálogo passado: query de domain e query genérica. */
  function setup(
    interests: unknown,
    candidates: Array<{ id: string; contentDomain: string | null; title: string }>,
  ) {
    const prisma = {
      runtimeAssessment: {
        findFirst: jest.fn().mockResolvedValue(null), // overallScore null -> START
      },
      activitySession: {
        findUnique: jest.fn().mockResolvedValue({ id: 'session-1', activityId: null }),
      },
      profile: {
        findUnique: jest.fn().mockResolvedValue({ interests }),
      },
      activity: {
        findFirst: jest.fn().mockImplementation(async ({ where }: any) => {
          const domain = where?.contentDomain;
          if (typeof domain === 'string') {
            return candidates.find((c) => c.contentDomain === domain) ?? null;
          }
          if (domain === null) {
            return candidates.find((c) => c.contentDomain === null) ?? null;
          }
          return null;
        }),
        create: jest.fn().mockImplementation(({ data }: any) =>
          Promise.resolve({
            id: `created-${data.contentDomain}`,
            contentDomain: data.contentDomain,
            title: data.title,
            estimatedMinutes: data.estimatedMinutes,
          }),
        ),
        findUnique: jest.fn().mockResolvedValue({ id: 'generic-a', title: 'Generic Activity', estimatedMinutes: 10 }),
      },
      recommendation: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: 'rec-1', ...args.data, expiresAt: new Date(Date.now() + 86_400_000) }),
        ),
      },
    };
    return { prisma, service: new RecommendationService(prisma as any) };
  }

  const domainQuery = (domain: string) =>
    expect.objectContaining({
      where: expect.objectContaining({ contentDomain: domain }),
    });
  const genericQuery = () =>
    expect.objectContaining({
      where: expect.objectContaining({ contentDomain: null }),
    });

  it('1. Business interest ["Negócios"] + Business Activity -> Business', async () => {
    const { prisma, service } = setup(['Negócios'], [SPORTS, BUSINESS]);
    const rec = await service.generate('user-1', 'session-1');

    expect(prisma.activity.findFirst).toHaveBeenCalledWith(domainQuery('business'));
    expect(rec.activityId).toBe('biz-a');
  });

  it('2. Sports interest ["Esportes"] + Sports Activity -> Sports', async () => {
    const { prisma, service } = setup(['Esportes'], [SPORTS, BUSINESS]);
    const rec = await service.generate('user-1', 'session-1');

    expect(prisma.activity.findFirst).toHaveBeenCalledWith(domainQuery('sports'));
    expect(rec.activityId).toBe('sports-a');
  });

  it('3. Business interest + somente Sports (sem conteúdo business) -> cria sob demanda business; NUNCA usa outro domínio', async () => {
    const { prisma, service } = setup(['Negócios'], [SPORTS]);
    const rec = await service.generate('user-1', 'session-1');

    // Genérica não é fallback p/ usuário com interesses; cria APENAS o domínio escolhido.
    expect(prisma.activity.create).toHaveBeenCalledTimes(1);
    expect(prisma.activity.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ contentDomain: 'business' }),
      }),
    );
    expect(rec.activityId).toBe('created-business');
  });

  it('4. Culture interest ["Cultura"] + somente Sports -> cria sob demanda Cultura (não Sports)', async () => {
    const { service } = setup(['Cultura'], [SPORTS]);
    const rec = await service.generate('user-1', 'session-1');

    expect(rec.activityId).toBe('created-culture');
  });

  it('5. Technology interest ["Tecnologia"] + somente Sports -> cria sob demanda Technology (não Sports)', async () => {
    const { service } = setup(['Tecnologia'], [SPORTS]);
    const rec = await service.generate('user-1', 'session-1');

    expect(rec.activityId).toBe('created-technology');
  });

  it('6. Sem interest (null/[]/não-array) -> legado preservado com ACTIVITY GENÉRICA contentDomain null', async () => {
    const { prisma, service } = setup(null, [SPORTS, GENERIC]);
    const rec = await service.generate('user-1', 'session-1');

    expect(rec.activityId).toBe('generic-a');
    // Nunca query de domain temático.
    expect(prisma.activity.findFirst).not.toHaveBeenCalledWith(domainQuery('sports'));
    expect(prisma.activity.create).not.toHaveBeenCalled();
  });

  it('7. Negócios + catálogo sem business: conteúdo sob demanda business (genérica NÃO é fallback p/ usuário com interesses)', async () => {
    const { prisma, service } = setup(['Negócios'], [SPORTS, GENERIC]);
    const rec = await service.generate('user-1', 'session-1');

    expect(prisma.activity.create).toHaveBeenCalledTimes(1);
    expect(prisma.activity.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ contentDomain: 'business' }),
      }),
    );
    expect(rec.activityId).toBe('created-business');
  });

  it('8. Exclusão da [SEED] preservada: domínio SÓ em queries com eligibility (isActive + title != [SEED])', async () => {
    const { prisma, service } = setup(['Esportes'], [SPORTS, BUSINESS]);
    await service.generate('user-1', 'session-1');

    expect(prisma.activity.findFirst).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({
          isActive: true,
          title: { not: { startsWith: '[SEED]' } },
          contentDomain: 'sports',
        }),
      }),
    );
  });

  it('9. START usuário business novo -> Business Activity (fallback de sem histórico)', async () => {
    const { service } = setup(['Negócios'], [SPORTS, BUSINESS]);
    const rec = await service.generate('user-1', 'session-1');

    expect(rec.activityId).toBe('biz-a');
    expect(rec.reason).toContain('atividade inicial');
    expect(rec.priority).toBe(1);
  });

  it('10. REINFORCE / CONTINUE / ADVANCE preservados (asserts unitários abaixo e na describe B2-20)', async () => {
    // Lógica intacta: REINFORCE repete a sessão; CONTINUE/ADVANCE usam
    // selectCandidate SEM alterar prioridade/TTL. Cobertura nas describes acima.
    expect(generateRecommendationDecision({}).type).toBe('START');
    expect(generateRecommendationDecision({ overallScore: 55 }).type).toBe('REINFORCE');
    expect(generateRecommendationDecision({ overallScore: 82 }).type).toBe('CONTINUE');
    expect(generateRecommendationDecision({ overallScore: 95 }).type).toBe('ADVANCE');
  });

  describe('RecommendationService — getCurrent respeita fallback temático', () => {
  it('getCurrent: business favor domain business (não sports)', async () => {
    const prisma = {
      profile: { findUnique: jest.fn().mockResolvedValue({ interests: ['Negócios'] }) },
      recommendation: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: 'rec-1', ...args.data, expiresAt: new Date(Date.now() + 86_400_000) }),
        ),
      },
      activity: {
        findFirst: jest.fn().mockImplementation(async ({ where }: any) => {
          if (where?.contentDomain === 'business') {
            return { id: 'biz-a', title: 'Talk Business' };
          }
          return null;
        }),
        create: jest.fn().mockImplementation(({ data }: any) =>
          Promise.resolve({
            id: `created-${data.contentDomain}`,
            contentDomain: data.contentDomain,
            title: data.title,
            estimatedMinutes: data.estimatedMinutes,
          }),
        ),
        findUnique: jest.fn().mockResolvedValue({ id: 'biz-a', title: 'Talk Business', estimatedMinutes: 10 }),
      },
    };
    const service = new RecommendationService(prisma as any);

    const current = await service.getCurrent('user-1');

    expect(prisma.activity.findFirst).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({ contentDomain: 'business' }),
      }),
    );
    expect(current.activityId).toBe('biz-a');
    expect(current.title).toBe('Talk Business');
  });

  it('case-insensitive: "NEGÓCIOS"/"Business" -> business; normalizeInterest confirma', async () => {
    expect(normalizeInterest('NEGÓCIOS')).toBe('business');
    expect(normalizeInterest('Business')).toBe('business');
  });
  });
});

describe('Regra definitiva — multi-interesse em ordem + criação sob demanda', () => {
  const CULTURE = { id: 'culture-a', contentDomain: 'culture', title: 'Culture Talk' };
  const SCIENCE = { id: 'science-a', contentDomain: 'science', title: 'Science Talk' };

  function setupOrdered(
    interests: string[],
    candidates: Array<{ id: string; contentDomain: string | null; title: string }>,
  ) {
    const prisma = {
      runtimeAssessment: { findFirst: jest.fn().mockResolvedValue(null) },
      activitySession: {
        findUnique: jest.fn().mockResolvedValue({ id: 'session-1', activityId: null }),
      },
      profile: { findUnique: jest.fn().mockResolvedValue({ interests }) },
      activity: {
        findFirst: jest.fn().mockImplementation(async ({ where }: any) => {
          const domain = where?.contentDomain;
          if (typeof domain === 'string') {
            return candidates.find((c) => c.contentDomain === domain) ?? null;
          }
          if (domain === null) {
            return candidates.find((c) => c.contentDomain === null) ?? null;
          }
          return null;
        }),
        create: jest.fn().mockImplementation(({ data }: any) =>
          Promise.resolve({
            id: `created-${data.contentDomain}`,
            contentDomain: data.contentDomain,
            title: data.title,
          }),
        ),
        findUnique: jest.fn().mockImplementation(async ({ where }: any) => {
          if (typeof where?.id === 'string' && where.id.startsWith('created-')) {
            return { id: where.id, title: 'Talk ' + where.id, estimatedMinutes: 10 };
          }
          return null;
        }),
      },
      recommendation: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({
            id: 'rec-1',
            ...args.data,
            expiresAt: new Date(Date.now() + 86_400_000),
          }),
        ),
      },
    };
    return { prisma, service: new RecommendationService(prisma as any) };
  }

  it('Cenário B: Cultura+Ciência+Entretenimento com conteúdo só em Ciência -> Ciência (ordem preservada, sem criar nada)', async () => {
    const { prisma, service } = setupOrdered(['Cultura', 'Ciência', 'Entretenimento'], [
      SCIENCE,
    ]);
    const rec = await service.getCurrent('user-1');

    expect(rec.activityId).toBe('science-a');
    expect(prisma.activity.create).not.toHaveBeenCalled();
  });

  it('Cenário D: nenhum dos três tem conteúdo -> cria APENAS para o PRIMEIRO (Cultura)', async () => {
    const { prisma, service } = setupOrdered(
      ['Cultura', 'Ciência', 'Entretenimento'],
      [],
    );
    const rec = await service.getCurrent('user-1');

    expect(prisma.activity.create).toHaveBeenCalledTimes(1);
    expect(prisma.activity.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ contentDomain: 'culture' }),
      }),
    );
    expect(rec.activityId).toBe('created-culture');
  });

  it('Empate: todos com atividade -> vence o PRIMEIRO na ordem armazenada', async () => {
    const { service } = setupOrdered(
      ['Entretenimento', 'Cultura', 'Ciência'],
      [CULTURE, SCIENCE],
    );
    const rec = await service.getCurrent('user-1');

    expect(rec.activityId).toBe('culture-a');
  });
});

describe('RecommendationService getCurrent — revalidação pelo interesse atual', () => {
  const TRAVEL_UUID = '4b207129-2a17-400c-a511-efaaad5e667f';
  const TRAVEL = {
    id: TRAVEL_UUID,
    contentDomain: 'travel',
    title: 'Let us Talk Travel — Conversation Practice',
    estimatedMinutes: 10,
  };
  const TECH = {
    id: 'tech-act',
    contentDomain: 'technology',
    title: 'Let us Talk Technology — Conversation Practice',
    estimatedMinutes: 10,
  };
  const GENERIC = {
    id: 'generic-act',
    contentDomain: null,
    title: 'Generic Activity',
    estimatedMinutes: 10,
  };

  function setupExisting(options: {
    interests?: string[] | null;
    recActivityId?: string | null;
    recExpired?: boolean;
    noRecommendation?: boolean;
    candidates?: Array<{
      id: string;
      contentDomain: string | null;
      title: string;
      estimatedMinutes: number;
    }>;
  }) {
    const store = options.candidates ?? [TRAVEL, TECH];
    const recActivityId = options.recActivityId ?? TRAVEL_UUID;
    const existing = options.noRecommendation
      ? null
      : {
          id: 'rec-1',
          userId: 'user-1',
          activityId: recActivityId,
          priority: 1,
          reason: 'old Travel recommendation',
          generatedAt: new Date(Date.now() - 1000),
          expiresAt: options.recExpired
            ? new Date(Date.now() - 1000)
            : new Date(Date.now() + 86_400_000),
        };

    const prisma = {
      profile: {
        findUnique: jest
          .fn()
          .mockResolvedValue({ interests: options.interests ?? [] }),
      },
      recommendation: {
        // respeita o TTL: expirada não é devolvida (equivale a inexistente)
        findFirst: jest.fn().mockImplementation(async () => {
          if (!existing) return null;
          return existing.expiresAt.getTime() > Date.now() ? existing : null;
        }),
        create: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({
            id: 'rec-new',
            ...args.data,
            expiresAt: new Date(Date.now() + 86_400_000),
          }),
        ),
        update: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: 'rec-1', ...args.data }),
        ),
      },
      activityCompletion: {
        // Sem conclusão registrada por padrão -> isActivityCompleted = false.
        findFirst: jest.fn().mockResolvedValue(null),
      },
      activity: {
        findFirst: jest.fn().mockImplementation(async ({ where }: any) => {
          const domain = where?.contentDomain;
          if (typeof domain === 'string') {
            return store.find((c) => c.contentDomain === domain) ?? null;
          }
          if (domain === null) {
            return store.find((c) => c.contentDomain === null) ?? null;
          }
          return null;
        }),
        findUnique: jest.fn().mockImplementation(async ({ where }: any) =>
          store.find((c) => c.id === where?.id) ?? null,
        ),
        create: jest.fn().mockImplementation(({ data }: any) => {
          const created = {
            id: `created-${data.contentDomain}`,
            contentDomain: data.contentDomain,
            title: data.title,
            estimatedMinutes: data.estimatedMinutes,
          };
          store.push(created);
          return Promise.resolve(created);
        }),
      },
    };
    return { prisma, store, service: new RecommendationService(prisma as any) };
  }

  it('TESTE 1 — Recommendation compatível: NÃO regenera (interests=travel, contentDomain=travel)', async () => {
    const { prisma, service } = setupExisting({ interests: ['Viagens'], recActivityId: TRAVEL_UUID });

    const current = await service.getCurrent('user-1');

    expect(current.activityId).toBe(TRAVEL_UUID);
    // Não deve regenerar desnecessariamente.
    expect(prisma.recommendation.create).not.toHaveBeenCalled();
    expect(prisma.recommendation.update).not.toHaveBeenCalled();
  });

  it('TESTE 2 — Recommendation incompatível: interesses=technology x Activity=travel -> regenera e passa a Technology', async () => {
    const { prisma, service } = setupExisting({ interests: ['Tecnologia'], recActivityId: TRAVEL_UUID });

    const current = await service.getCurrent('user-1');

    expect(current.activityId).not.toBe(TRAVEL_UUID);
    expect(current.activityId).toBe('tech-act');
    expect(prisma.recommendation.update).toHaveBeenCalledTimes(1);
    expect(prisma.recommendation.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ activityId: 'tech-act' }),
      }),
    );
  });

  it('TESTE 3 — Múltiplos interesses respeitam a ordem de resolveInterestDomains', async () => {
    // Tecnologia vem antes de Ciência => vence technology.
    const science = {
      id: 'science-act',
      contentDomain: 'science',
      title: 'Science Talk',
      estimatedMinutes: 10,
    };
    const { prisma, service } = setupExisting({
      interests: ['Tecnologia', 'Ciência'],
      recActivityId: TRAVEL_UUID,
      candidates: [TRAVEL, TECH, science],
    });

    const current = await service.getCurrent('user-1');

    expect(current.activityId).toBe('tech-act');
    expect(prisma.recommendation.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ activityId: 'tech-act' }),
      }),
    );
  });

  it('TESTE 4 — Recommendation inexistente: preserva generateFallback (START)', async () => {
    const { prisma, service } = setupExisting({
      interests: ['Tecnologia'],
      noRecommendation: true,
    });

    const current = await service.getCurrent('user-1');

    // sem Recommendation ativa => generateFallback via selectCandidate -> Tech
    expect(current.activityId).toBe('tech-act');
    expect(prisma.recommendation.create).toHaveBeenCalledTimes(1);
    expect(prisma.recommendation.create).toHaveBeenCalledWith(
      expect.objectContaining({ data: expect.objectContaining({ priority: 1 }) }),
    );
  });
  // TSTS-CONTINUE

  it('TESTE 5 — Recommendation expirada: comportamento atual de TTL', async () => {
    const { prisma, service } = setupExisting({
      interests: ['Tecnologia'],
      recActivityId: TRAVEL_UUID,
      recExpired: true,
    });

    const current = await service.getCurrent('user-1');

    // TTL expirado => fallback regenera com nova linha (create).
    expect(current.activityId).toBe('tech-act');
    expect(prisma.recommendation.create).toHaveBeenCalledTimes(1);
  });

  it('TESTE 6 — Interesse alterado (Travel -> Technology): NÃO devolve a Recommendation Travel antiga', async () => {
    const { service } = setupExisting({ interests: ['Tecnologia'], recActivityId: TRAVEL_UUID });

    const current = await service.getCurrent('user-1');

    expect(current.activityId).not.toBe(TRAVEL_UUID);
    expect(current.title).toBe('Let us Talk Technology — Conversation Practice');
  });

  it('TESTE 7 — Activity antiga (Travel) permanece intacta', async () => {
    const { prisma, service, store } = setupExisting({
      interests: ['Tecnologia'],
      recActivityId: TRAVEL_UUID,
    });

    const before = store.find((c) => c.id === TRAVEL_UUID);
    await service.getCurrent('user-1');
    const after = store.find((c) => c.id === TRAVEL_UUID);

    // Nunca cria/altera a Activity antiga; apenas reatribui a Recommendation.
    expect(prisma.activity.create).not.toHaveBeenCalled();
    expect(after).toEqual(before);
    expect(after!.contentDomain).toBe('travel');
  });

  it('TESTE 8 — Caso real Supabase: interests=[Tecnologia], recomenda Travel uuid, Activity travel', async () => {
    const { service } = setupExisting({ interests: ['Tecnologia'], recActivityId: TRAVEL_UUID });

    const current = await service.getCurrent('user-1');

    // Travel NÃO é devolvida; gera compatível com Tecnologia.
    expect(current.activityId).not.toBe(TRAVEL_UUID);
    expect(current.title).toBe('Let us Talk Technology — Conversation Practice');
  });

  it('Legado sem interests: revalidação NÃO é aplicada (preserva comportamento atual)', async () => {
    const { prisma, service } = setupExisting({
      interests: null,
      recActivityId: 'generic-act',
      candidates: [GENERIC],
    });

    const current = await service.getCurrent('user-1');

    expect(current.activityId).toBe('generic-act');
    expect(prisma.recommendation.create).not.toHaveBeenCalled();
    expect(prisma.recommendation.update).not.toHaveBeenCalled();
  });

  it('Interesse sem Activity existente: reutiliza ensureDomainActivity (cria sob demanda)', async () => {
    const { service } = setupExisting({
      interests: ['Tecnologia'],
      recActivityId: TRAVEL_UUID,
      candidates: [TRAVEL], // só travel; Tech não existe no catálogo
    });

    const current = await service.getCurrent('user-1');

    expect(current.activityId).toBe('created-technology');
    expect(current.title).toBe('Let us Talk Technology — Conversation Practice');
  });
});

describe('B16-A — anti-repetição acidental (Recommendation) e REINFORCE v1', () => {
  const TRAVEL_UUID = '4e32ca19-1111-400c-a511-efaaad5e667f';

  /** setup para getCurrent com Recommendation APONTANDO a uma Activity concluída. */
  function setupRecipeCompleted() {
    const completed = {
      id: TRAVEL_UUID,
      contentDomain: 'travel',
      title: 'Let us Talk Travel — Conversation Practice',
      estimatedMinutes: 10,
    };
    const prisma: any = {
      recommendation: {
        findFirst: jest.fn().mockResolvedValue({
          id: 'rec-completed',
          activityId: TRAVEL_UUID,
          priority: 2,
          reason: 'antiga',
          generatedAt: new Date(),
          expiresAt: new Date(Date.now() + 86_400_000),
        }),
        create: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: 'rec-new', ...args.data }),
        ),
        update: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: 'rec-new', ...args.data }),
        ),
      },
      profile: {
        findUnique: jest.fn().mockResolvedValue({ interests: ['Viagens'] }),
      },
      activityCompletion: {
        findFirst: jest.fn().mockImplementation(({ where }: any) => {
          return Promise.resolve(
            where?.activityId === TRAVEL_UUID && where?.userId === 'user-1'
              ? { id: 'comp-1', userId: 'user-1', activityId: TRAVEL_UUID }
              : null,
          );
        }),
      },
      activity: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation(({ data }: any) =>
          Promise.resolve({
            id: 'created-travel',
            contentDomain: data.contentDomain,
            title: data.title,
          }),
        ),
        findUnique: jest.fn().mockResolvedValue(completed),
      },
    };
    return { prisma, service: new RecommendationService(prisma as any) };
  }

  it('START: Activity já concluída não é escolhida (filtro completions none)', async () => {
    // Usuário legado SEM interesses -> caminho genérico (contentDomain null).
    // A única Activity do catálogo já foi concluída, então `firstActivityId`
    // deve aplicar `completions: { none }` e NÃO retorná-la.
    const prisma: any = {
      profile: {
        findUnique: jest.fn().mockResolvedValue({ interests: null }),
      },
      activity: {
        findFirst: jest.fn().mockImplementation(({ where }: any) => {
          // Simula Activity JÁ concluída: com o filtro anti-repetição presente,
          // ela NÃO é elegível (retorna null).
          if (where?.completions?.none?.userId === 'user-1') return null;
          return { id: 'generic-concluida', contentDomain: null, title: 'G' };
        }),
      },
    };
    const service = new RecommendationService(prisma as any);

    const first = await (service as any).firstActivityId('user-1');

    expect(first).toBeNull();
    expect(prisma.activity.findFirst).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({
          completions: { none: { userId: 'user-1' } },
        }),
      }),
    );
  });

  it('Recommendation: Activity já concluída não é oferecida acidentalmente (getCurrent regenera)', async () => {
    const { prisma, service } = setupRecipeCompleted();

    const current = await service.getCurrent('user-1');

    // A rec antiga apontava para Activity concluída → regenera; a nova não é a
    // já-concluída (cria sob demanda travel, sem completion).
    expect(current.activityId).not.toBe(TRAVEL_UUID);
    expect(current.activityId).toBe('created-travel');
    expect(prisma.recommendation.update).toHaveBeenCalled();
  });
it('REINFORCE v1: a mesma Activity pode iniciar nova ActivitySession (POST /activity-session)', async () => {
    // REINFORCE usa a activityId da PRÓPRIA sessão (repetição intencional),
    // mapeado em generate(). ActivitySession não tem unique(userId, activityId)
    // → nova sessão é permitida no banco (evidência do schema).
    const prisma: any = {
      runtimeAssessment: {
        findFirst: jest.fn().mockResolvedValue({ overallScore: 60 }), // <70 REINFORCE
      },
      activitySession: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'session-1',
          activityId: 'activity-1',
          userId: 'user-1',
        }),
      },
      recommendation: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: 'rec-r', ...args.data }),
        ),
      },
    };
    const service = new RecommendationService(prisma as any);

    const rec = await service.generate('user-1', 'session-1');

    // REINFORCE repete a MESMA Activity da sessão (intencional), prioridade 3.
    expect(rec.activityId).toBe('activity-1');
    expect(rec.priority).toBe(3);
  });

  it('ActivityCompletion: conclusão anterior permanece intacta após REINFORCE', async () => {
    // generate() NÃO toca em activityCompletion — não cria/reescreve/remove.
    const prisma: any = {
      runtimeAssessment: {
        findFirst: jest.fn().mockResolvedValue({ overallScore: 55 }),
      },
      activitySession: {
        findUnique: jest.fn().mockResolvedValue({ id: 's', activityId: 'a' }),
      },
      recommendation: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: 'rec-x', ...args.data }),
        ),
      },
    };
    const service = new RecommendationService(prisma as any);

    await service.generate('user-1', 's');

    expect(prisma.activityCompletion).toBeUndefined();
    expect(prisma.recommendation.create).toHaveBeenCalledTimes(1);
  });

  it('ADVANCE: nenhuma regra de dificuldade/level nova é introduzida', async () => {
    const prisma: any = {
      runtimeAssessment: {
        findFirst: jest.fn().mockResolvedValue({ overallScore: 95 }), // >=90 ADVANCE
      },
      activitySession: {
        findUnique: jest.fn().mockResolvedValue({ id: 's', activityId: 'a' }),
      },
      profile: {
        findUnique: jest.fn().mockResolvedValue({ interests: null }),
      },
      activity: {
        findFirst: jest.fn().mockResolvedValue(null),
      },
      recommendation: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation((args: any) =>
          Promise.resolve({ id: 'rec-a', ...args.data }),
        ),
      },
    };
    const service = new RecommendationService(prisma as any);

    const rec = await service.generate('user-1', 's');

    // ADVANCE segue por nextActivityId (interesse + anti-repetição), SEM filtro
    // de difficulty/level (não implementado nesta versão) — não há query de
    // difficulty e, sem candidato, preserva a atividade da sessão.
    expect(rec.activityId).toBe('a');
    expect(prisma.activity.findFirst).not.toHaveBeenCalledWith(
      expect.objectContaining({ where: expect.objectContaining({ difficulty: expect.any(String) }) }),
    );
  });
});