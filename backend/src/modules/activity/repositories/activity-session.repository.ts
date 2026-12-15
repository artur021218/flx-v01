import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class ActivitySessionRepository {
  constructor(private readonly prisma: PrismaService) {}

  async create(data: { userId: string; activityId: string }) {
    return this.prisma.activitySession.create({
      data: {
        userId: data.userId,
        activityId: data.activityId,
        status: 'CREATED',
        startedAt: new Date(),
      },
    });
  }

  async findById(id: string) {
    return this.prisma.activitySession.findUnique({
      where: { id },
      include: { activity: { include: { topics: { orderBy: { sequence: 'asc' } } } } },
    });
  }

  async update(id: string, data: { status?: string; currentTopic?: number; finishedAt?: Date; durationSeconds?: number }) {
    return this.prisma.activitySession.update({ where: { id }, data });
  }

  /**
   * Resume discovery (READ-ONLY).
   *
   * Localiza a execução retomável mais recente do usuário: a RuntimeState cujo
   * status seja 'ACTIVE' (criada ao entrar no runtime) ou 'IN_PROGRESS'
   * (após a primeira interação), ordenada por updatedAt DESC. NÃO escreve
   * nada, NÃO muda status e NÃO usa ActivitySession.status (mantém-se fiel
   * ao contrato de retomada: RuntimeState.status é a fonte canônica).
   *
   * Estados elegíveis para Resume: ACTIVE e IN_PROGRESS (execução ainda não
   * concluída). COMPLETED não é elegível. A seleção preserva a política atual
   * (estados elegíveis + updatedAt DESC + LIMIT 1). O Activity.content_domain
   * é trazido apenas para a checagem de compatibilidade com os interesses
   * atuais do perfil feita no service (não altera a seleção).
   */
  async findLatestActiveResume(userId: string) {
    return this.prisma.runtimeState.findFirst({
      where: {
        status: { in: ['ACTIVE', 'IN_PROGRESS'] },
        session: { userId },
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
  }
}