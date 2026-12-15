import { ActivitySessionRepository } from './activity-session.repository';

/**
 * TESTE 6 (nível query) — a regra de seleção de resume preserva a política
 * atual (mais recente + LIMIT 1) e passa a considerar os estados elegíveis
 * para Resume:
 *   WHERE status IN ('ACTIVE', 'IN_PROGRESS') AND session.userId = :userId
 *   ORDER BY updatedAt DESC (mais recente)
 *   LIMIT 1 (findFirst)
 *
 * COMPLETED não é elegível (execução concluída). A única mudança funcional é
 * o filtro de status; o include de Activity.content_domain, usado pelo
 * service apenas para a verificação de compatibilidade com os interesses
 * atuais, permanece intacto.
 */

describe('ActivitySessionRepository.findLatestActiveResume', () => {
  it('busca a RuntimeState elegível mais recente (ACTIVE ou IN_PROGRESS, updatedAt DESC) incluindo o content_domain da Activity', async () => {
    const prisma = {
      runtimeState: {
        findFirst: jest.fn().mockResolvedValue(null),
      },
    };
    const repo = new ActivitySessionRepository(prisma as any);

    await repo.findLatestActiveResume('user-1');

    expect(prisma.runtimeState.findFirst).toHaveBeenCalledTimes(1);
    expect(prisma.runtimeState.findFirst).toHaveBeenCalledWith({
      where: {
        status: { in: ['ACTIVE', 'IN_PROGRESS'] },
        session: { userId: 'user-1' },
      },
      orderBy: { updatedAt: 'desc' },
      include: {
        session: {
          select: {
            id: true,
            activityId: true,
            activity: { select: { contentDomain: true } },
          },
        },
      },
    });
  });
});