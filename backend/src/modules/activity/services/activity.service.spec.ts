import { ActivityService } from './activity.service';

describe('ActivityService — catálogo por interesses', () => {
  function setup(options?: { interests?: unknown }) {
    const repo = {
      findAll: jest.fn().mockResolvedValue([{ id: 'all' }]),
      findAllForDomains: jest.fn().mockResolvedValue([{ id: 'filtered' }]),
      findById: jest.fn().mockResolvedValue(null),
    };
    const prisma = {
      profile: {
        findUnique: jest.fn().mockResolvedValue({
          userId: 'user-1',
          interests: options?.interests ?? null,
        }),
      },
    };
    return {
      service: new ActivityService(repo as any, prisma as any),
      repo,
      prisma,
    };
  }

  it('sem interesses (legado) mantém catálogo completo', async () => {
    const { service, repo } = setup({ interests: null });
    const catalog = await service.getCatalog('user-1');
    expect(catalog).toEqual([{ id: 'filtered' }]);
    // `findAllForDomains(null)` devolve o catálogo completo no repository.
    expect(repo.findAllForDomains).toHaveBeenCalledWith(null);
  });

  it('com interesses resolve domínios e filtra o catálogo (nunca fora do domínio)', async () => {
    const { service, repo, prisma } = setup({
      interests: ['Esportes'],
    });
    const catalog = await service.getCatalog('user-1');
    expect(catalog).toEqual([{ id: 'filtered' }]);
    expect(repo.findAllForDomains).toHaveBeenCalledWith(['sports']);
    expect(prisma.profile.findUnique).toHaveBeenCalledWith({
      where: { userId: 'user-1' },
    });
  });

  it('interesses múltiplos preservam ordem e deduplicam domínios', async () => {
    const { service, repo } = setup({
      interests: ['Ciência', 'Esportes', 'ciência'],
    });
    await service.getCatalog('user-1');
    expect(repo.findAllForDomains).toHaveBeenCalledWith(['science', 'sports']);
  });
});
