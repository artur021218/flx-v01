import 'reflect-metadata';
import { Reflector } from '@nestjs/core';
import { ActivitySessionService } from './activity-session.service';
import { ActivitySessionController } from '../controllers/activity-session.controller';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';

/**
 * Resume discovery (Read-Only) — fl_activity_session + fl_runtime_state +
 * compatibilidade com os interesses atuais (fl_profile.interests).
 *
 * Contrato:
 *   - GET /activity-session/resume é READ-ONLY e derivado do JWT (userId);
 *   - descobre a RuntimeState elegível mais recente (status ACTIVE ou
 *     IN_PROGRESS, ordenada por updatedAt DESC);
 *   - ignora execuções COMPLETED / RuntimeState não elegível;
 *   - sem execução ativa → 200 { hasActiveSession: false } (nunca lança);
 *   - execução ativa só é oferecida se Activity.content_domain pertencer aos
 *     domínios resolvidos de fl_profile.interests (resolveInterestDomains —
 *     mesma semântica do RecommendationService);
 *   - Session incompatível NÃO é apagada nem alterada — só deixa de ser
 *     oferecida como resume;
 *   - legado: interests null/[]/não-array → compatível (comportamento anterior).
 */

describe('ActivitySessionService.getResume (Resume discovery + compatibilidade)', () => {
  function buildService(repoMock: any, prismaMock: any) {
    // O segundo parâmetro (ActivityRepository) não é usado por getResume.
    // O 4º parâmetro (ProgressionService) não é usado por getResume.
    return new ActivitySessionService(repoMock as any, {} as any, prismaMock, {} as any);
  }

  function prismaWithInterests(interests: unknown) {
    return {
      profile: { findUnique: jest.fn().mockResolvedValue({ interests }) },
    };
  }

  const activeState = {
    sessionId: 'exec-1',
    status: 'ACTIVE',
    currentTopic: 3,
    position: 0,
    completedTopics: 2,
    updatedAt: new Date('2026-08-24T10:00:00.000Z'),
    session: {
      id: 'exec-1',
      activityId: 'act-1',
      activity: { contentDomain: 'technology' },
    },
  };

  // Estado que reproduz o bug do E2E: após a primeira interação, o Runtime
  // grava RuntimeState.status = 'IN_PROGRESS' (runtime.service.ts) e o Resume
  // não deve mais perdê-la — a execução continua retomável.
  const inProgressState = {
    ...activeState,
    status: 'IN_PROGRESS',
  };

  function stateWithDomain(contentDomain: string | null) {
    return {
      ...activeState,
      session: { ...activeState.session, activity: { contentDomain } },
    };
  }

  it('[TESTE 1] retorna a Session quando o content_domain pertence aos interesses atuais', async () => {
    const repo = { findLatestActiveResume: jest.fn().mockResolvedValue(activeState) };
    const prisma = prismaWithInterests(['Tecnologia']);
    const service = buildService(repo, prisma);

    const result = await service.getResume('user-1');

    expect(repo.findLatestActiveResume).toHaveBeenCalledWith('user-1');
    expect(prisma.profile.findUnique).toHaveBeenCalledWith({ where: { userId: 'user-1' } });
    expect(result).toEqual({
      hasActiveSession: true,
      activitySessionId: 'exec-1',
      activityId: 'act-1',
      currentTopic: 3,
      runtimeStatus: 'ACTIVE',
      updatedAt: '2026-08-24T10:00:00.000Z',
    });
  });

  it('[bug E2E] executou a primeira interação (RuntimeState IN_PROGRESS) compatível → Resume continua oferecido', async () => {
    // Após a primeira interação o Runtime grava status IN_PROGRESS; o Resume
    // deve devolver hasActiveSession:true (reproduz o cenário que quebrou no E2E).
    const repo = { findLatestActiveResume: jest.fn().mockResolvedValue(inProgressState) };
    const prisma = prismaWithInterests(['Tecnologia']);
    const service = buildService(repo, prisma);

    const result = await service.getResume('user-1');

    expect(repo.findLatestActiveResume).toHaveBeenCalledWith('user-1');
    expect(result).toEqual({
      hasActiveSession: true,
      activitySessionId: 'exec-1',
      activityId: 'act-1',
      currentTopic: 3,
      runtimeStatus: 'IN_PROGRESS',
      updatedAt: '2026-08-24T10:00:00.000Z',
    });
  });

  it('[bug E2E] executou em andamento (IN_PROGRESS) + interesse incompatível → sem resume e sem tocar em registros', async () => {
    const inProgressTravel = {
      ...inProgressState,
      session: { ...inProgressState.session, activity: { contentDomain: 'travel' } },
    };
    const repo = { findLatestActiveResume: jest.fn().mockResolvedValue(inProgressTravel) };
    const prisma = prismaWithInterests(['Tecnologia']);
    const service = buildService(repo, prisma);

    const result = await service.getResume('user-1');

    expect(result).toEqual({ hasActiveSession: false });
    expect(repo.findLatestActiveResume).toHaveBeenCalledTimes(1);
    expect(prisma.profile.findUnique).toHaveBeenCalledTimes(1);
    expect((repo as any).update).toBeUndefined();
    expect((repo as any).delete).toBeUndefined();
  });

  it('[TESTE 4] Activity concluída (RuntimeState COMPLETED) não aparece como resume', async () => {
    // A regra atual de seleção filtra apenas estados elegíveis (ACTIVE /
    // IN_PROGRESS) na query do repositório; um estado COMPLETED nunca é retornado.
    const repo = { findLatestActiveResume: jest.fn().mockResolvedValue(null) };
    const service = buildService(repo, prismaWithInterests(['Tecnologia']));

    const result = await service.getResume('user-1');

    expect(repo.findLatestActiveResume).toHaveBeenCalledWith('user-1');
    expect(result).toEqual({ hasActiveSession: false });
  });

  it('[TESTE 5] nenhuma Session ativa → hasActiveSession false (200, nunca lança)', async () => {
    const repo = { findLatestActiveResume: jest.fn().mockResolvedValue(null) };
    const service = buildService(repo, prismaWithInterests([]));

    await expect(service.getResume('user-x')).resolves.toEqual({
      hasActiveSession: false,
    });
  });

  it('[TESTE 6] RuntimeState ACTIVE compatível: delegação preservada e a verificação não quebra o resume', async () => {
    // A regra de seleção (ACTIVE + ORDER BY updatedAt DESC + LIMIT 1) vive no
    // repositório (assertada em activity-session.repository.spec.ts); este
    // teste confirma que o service mantém a delegação e o mapeamento intactos.
    const repo = { findLatestActiveResume: jest.fn().mockResolvedValue(activeState) };
    const prisma = prismaWithInterests(['Tecnologia']);
    const service = buildService(repo, prisma);

    const result = await service.getResume('user-1');

    expect(repo.findLatestActiveResume).toHaveBeenCalledTimes(1);
    expect(result).toMatchObject({ hasActiveSession: true, activitySessionId: 'exec-1' });
  });

  it('[TESTE 2] NÃO retorna a Session quando o content_domain não pertence aos interesses atuais', async () => {
    const repo = {
      findLatestActiveResume: jest.fn().mockResolvedValue(stateWithDomain('travel')),
    };
    const prisma = prismaWithInterests(['Tecnologia']);
    const service = buildService(repo, prisma);

    const result = await service.getResume('user-1');

    expect(result).toEqual({ hasActiveSession: false });
  });

  it('[TESTE 3] mudança de interesse (Technology → Travel) deixa de oferecer a antiga Session', async () => {
    const repo = {
      findLatestActiveResume: jest.fn().mockResolvedValue(stateWithDomain('technology')),
    };

    const tech = buildService(repo, prismaWithInterests(['Tecnologia']));
    await expect(tech.getResume('user-1')).resolves.toMatchObject({
      hasActiveSession: true,
      activityId: 'act-1',
    });

    const travel = buildService(repo, prismaWithInterests(['Viagens']));
    await expect(travel.getResume('user-1')).resolves.toEqual({
      hasActiveSession: false,
    });
  });

  it('[TESTE 7] Session incompatível NÃO é apagada nem alterada', async () => {
    const repo = {
      findLatestActiveResume: jest.fn().mockResolvedValue(stateWithDomain('travel')),
    };
    const prisma = prismaWithInterests(['Tecnologia']);
    const service = buildService(repo, prisma);

    const result = await service.getResume('user-1');

    expect(result).toEqual({ hasActiveSession: false });
    expect(repo.findLatestActiveResume).toHaveBeenCalledTimes(1);
    expect((repo as any).update).toBeUndefined();
    expect((repo as any).delete).toBeUndefined();
  });

  it('[TESTE 8] caso real: interests=[Tecnologia] + Activity travel ACTIVE → sem resume e sem tocar em registros', async () => {
    const repo = {
      findLatestActiveResume: jest
        .fn()
        .mockResolvedValue(stateWithDomain('travel')),
    };
    const prisma = prismaWithInterests(['Tecnologia']);
    const service = buildService(repo, prisma);

    const result = await service.getResume('user-1');

    expect(result).toEqual({ hasActiveSession: false });
    expect(prisma.profile.findUnique).toHaveBeenCalledTimes(1);
    expect(repo.findLatestActiveResume).toHaveBeenCalledTimes(1);
  });

  it('legado preservado: interests null → Session é retomada normalmente', async () => {
    const repo = { findLatestActiveResume: jest.fn().mockResolvedValue(activeState) };
    const prisma = prismaWithInterests(null);
    const service = buildService(repo, prisma);

    await expect(service.getResume('user-1')).resolves.toMatchObject({
      hasActiveSession: true,
    });
  });

  it('legado preservado: interests [] → Session é retomada normalmente', async () => {
    const repo = { findLatestActiveResume: jest.fn().mockResolvedValue(activeState) };
    const prisma = prismaWithInterests([]);
    const service = buildService(repo, prisma);

    await expect(service.getResume('user-1')).resolves.toMatchObject({
      hasActiveSession: true,
    });
  });

  it('interesses definidos + Activity sem content_domain → incompatível (mesma semântica do Recommendation)', async () => {
    const repo = {
      findLatestActiveResume: jest.fn().mockResolvedValue(stateWithDomain(null)),
    };
    const prisma = prismaWithInterests(['Tecnologia']);
    const service = buildService(repo, prisma);

    await expect(service.getResume('user-1')).resolves.toEqual({
      hasActiveSession: false,
    });
  });

  it('perfil inexistente → legado preservado (sem interesses para comparar)', async () => {
    const repo = { findLatestActiveResume: jest.fn().mockResolvedValue(activeState) };
    const prisma = {
      profile: { findUnique: jest.fn().mockResolvedValue(null) },
    };
    const service = buildService(repo, prisma);

    await expect(service.getResume('user-1')).resolves.toMatchObject({
      hasActiveSession: true,
    });
  });

  it('é estritamente read-only (nenhuma escrita em ActivitySession)', async () => {
    const repo = {
      findLatestActiveResume: jest.fn().mockResolvedValue(activeState),
      // Se o service tentasse escrever, o método não existiria → TypeError.
    };
    const service = buildService(repo, prismaWithInterests(['Tecnologia']));

    await service.getResume('user-1');

    expect(repo.findLatestActiveResume).toHaveBeenCalledTimes(1);
    expect((repo as any).create).toBeUndefined();
    expect((repo as any).update).toBeUndefined();
  });
});

describe('ActivitySessionController — GET /activity-session/resume (auth)', () => {
  it('controller está protegido por JwtAuthGuard (401 para requisições não autenticadas)', () => {
    // NestJS guarda a metadata de guards na chave canônica '__guards__'.
    const reflector = new Reflector();
    const guards = reflector.getAllAndOverride('__guards__', [
      ActivitySessionController,
    ]);

    expect(Array.isArray(guards)).toBe(true);
    expect(guards).toContain(JwtAuthGuard);
  });
});