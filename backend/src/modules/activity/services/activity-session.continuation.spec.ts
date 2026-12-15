import 'reflect-metadata';
import { NotFoundException } from '@nestjs/common';
import { ActivitySessionService } from './activity-session.service';

/**
 * B16-D — REINFORCE V1 (Implementação no Backend).
 *
 * Orquestrador `resolveContinuation`: conecta o gate `overallScore` já usado
 * pelo decider determinístico (`generateRecommendationDecision`) à criação de
 * uma NOVA ActivitySession apontando para a MESMA Activity, apenas quando o
 * score da sessão concluída for < 70.
 *
 * Preservações não-negociáveis:
 *   - A ActivityCompletion da tentativa anterior NUNCA é tocada;
 *   - CONTINUE / ADVANCE / START retornam decisão SEM gerar sessão (Gold Path,
 *     engines de avanço e primeira experiência intocados);
 *   - REINFORCE é reuso intencional e NÃO engata no filtro de anti-repetição
 *     da Recommendation.
 */

describe('Adaptive Continuity — REINFORCE V1 (resolveSession)', () => {
  const USER = 'user-1';
  const SOURCE_SESSION = 'source-sess-1';
  const SAME_ACTIVITY = 'act-X';

  const sourceSession = {
    id: SOURCE_SESSION,
    userId: USER,
    activityId: SAME_ACTIVITY,
  };

  function buildService(repoMock: any, prismaMock: any) {
    // ActivityRepository e ProgressionService não são usados por resolveContinuation.
    return new ActivitySessionService(
      repoMock as any,
      {} as any,
      prismaMock as any,
      {} as any,
    );
  }

  function prismaWithScore(overallScore: number | null) {
    return {
      activitySession: { findUnique: jest.fn().mockResolvedValue(sourceSession) },
      runtimeAssessment: {
        findFirst: jest.fn().mockResolvedValue({ overallScore }),
      },
    };
  }
it('REINFORCE: overallScore < 70 redireciona para a MESMA Activity e gera uma NOVA ActivitySession', async () => {
    const repo = { create: jest.fn().mockResolvedValue({ id: 'RETRY-SESS-1' }) };
    const prisma = prismaWithScore(55);
    const service = buildService(repo, prisma);

    const result = await service.resolveContinuation(USER, SOURCE_SESSION);

    expect(result).toEqual({
      state: 'REINFORCE',
      activityId: SAME_ACTIVITY,
      retryActivityId: SAME_ACTIVITY,
      sessionId: 'RETRY-SESS-1',
    });
    expect(repo.create).toHaveBeenCalledTimes(1);
    expect(repo.create).toHaveBeenCalledWith({ userId: USER, activityId: SAME_ACTIVITY });
  });

  it('REINFORCE: NÃO toca a ActivityCompletion da tentativa anterior (histórico preservado)', async () => {
    const repo = { create: jest.fn().mockResolvedValue({ id: 's-retry' }) };
    const prisma = {
      activitySession: { findUnique: jest.fn().mockResolvedValue(sourceSession) },
      runtimeAssessment: { findFirst: jest.fn().mockResolvedValue({ overallScore: 40 }) },
      // Sem activityCompletion: se o service tentasse ler/gravar, lançaria TypeError.
      activityCompletion: undefined,
    };
    const service = buildService(repo, prisma);

    await service.resolveContinuation(USER, SOURCE_SESSION);

    expect(prisma.activityCompletion).toBeUndefined();
  });

  it('CONTINUE: 70 <= score < 90 mantém o Gold Path — retorna decisão SEM gerar sessão', async () => {
    const repo = { create: jest.fn() };
    const prisma = {
      activitySession: { findUnique: jest.fn().mockResolvedValue(sourceSession) },
      runtimeAssessment: { findFirst: jest.fn().mockResolvedValue({ overallScore: 75 }) },
      activityCompletion: undefined,
    };
    const service = buildService(repo, prisma);

    const result = await service.resolveContinuation(USER, SOURCE_SESSION);

    expect(result).toEqual({ state: 'CONTINUE' });
    expect(repo.create).not.toHaveBeenCalled();
    expect(prisma.activityCompletion).toBeUndefined();
  });

  it('ADVANCE: score >= 90 retorna decisão SEM gerar sessão e sem efeitos colaterais', async () => {
    const repo = { create: jest.fn() };
    const prisma = {
      activitySession: { findUnique: jest.fn().mockResolvedValue(sourceSession) },
      runtimeAssessment: { findFirst: jest.fn().mockResolvedValue({ overallScore: 95 }) },
      activityCompletion: undefined,
      competencyProgress: undefined,
    };
    const service = buildService(repo, prisma);

    const result = await service.resolveContinuation(USER, SOURCE_SESSION);

    expect(result).toEqual({ state: 'ADVANCE' });
    expect(repo.create).not.toHaveBeenCalled();
    expect(prisma.activityCompletion).toBeUndefined();
    expect(prisma.competencyProgress).toBeUndefined();
  });

  it('START: score == null retorna decisão sem gerar sessão (primeira experiência não perturbada)', async () => {
    const repo = { create: jest.fn() };
    const prisma = {
      activitySession: { findUnique: jest.fn().mockResolvedValue(sourceSession) },
      runtimeAssessment: { findFirst: jest.fn().mockResolvedValue({ overallScore: null }) },
      activityCompletion: undefined,
    };
    const service = buildService(repo, prisma);

    const result = await service.resolveContinuation(USER, SOURCE_SESSION);

    expect(result).toEqual({ state: 'START' });
    expect(repo.create).not.toHaveBeenCalled();
    expect(prisma.activityCompletion).toBeUndefined();
  });

  it('rejeita sessão inexistente ou de OUTRO usuário (não vaza dados entre usuários)', async () => {
    const service = buildService(
      { create: jest.fn() },
      {
        activitySession: { findUnique: jest.fn().mockResolvedValue(null) },
        runtimeAssessment: { findFirst: jest.fn() },
      },
    );

    await expect(service.resolveContinuation('user-other', SOURCE_SESSION)).rejects.toBeInstanceOf(
      NotFoundException,
    );
  });

  it('anti-repeat da Recommendation intacta: REINFORCE passa por sessionRepo, não por seleção algorítmica', async () => {
    const repo = { create: jest.fn().mockResolvedValue({ id: 's-retry-3' }) };
    const prisma = prismaWithScore(60);
    const service = buildService(repo, prisma);

    const result = await service.resolveContinuation(USER, SOURCE_SESSION);

    // Direcionamento feito pela activity da própria sessão (mesmo activityId),
    // sem recomendação algorítmica por preferência.
    expect(result).toMatchObject({ state: 'REINFORCE', activityId: SAME_ACTIVITY });
    expect(repo.create).toHaveBeenCalledWith({ userId: USER, activityId: SAME_ACTIVITY });
  });
});