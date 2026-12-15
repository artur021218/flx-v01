import { Injectable, NotFoundException } from '@nestjs/common';
import { ActivityRepository } from '../repositories/activity.repository';
import { PrismaService } from '../../../core/database/prisma';
import { resolveInterestDomains } from '../utils/interest-normalizer';

@Injectable()
export class ActivityService {
  constructor(
    private readonly repo: ActivityRepository,
    private readonly prisma: PrismaService,
  ) {}

  /**
   * Catálogo de atividades filtrado pelos interesses ATUAIS do perfil.
   * Fonte única da regra: `fl_profile.interests` via `resolveInterestDomains`
   * (mesma semântica da Recommendation). Usuário legado sem interesses mantém
   * o catálogo completo.
   *
   * Isso garante que uma atividade de domínio fora dos interesses (ex:
   * Health quando o aluno escolheu Sports) nunca seja oferecida/aberta pelo
   * catálogo — impossibilitando a regressão Sports → Health no fluxo real.
   */
  async getCatalog(userId: string) {
    const profile = await this.prisma.profile.findUnique({ where: { userId } });
    const domains = resolveInterestDomains(profile?.interests);
    return this.repo.findAllForDomains(domains);
  }

  async getActivity(id: string) {
    const activity = await this.repo.findById(id);
    if (!activity) throw new NotFoundException('Activity not found');
    return activity;
  }
}
