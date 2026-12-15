import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class ActivityRepository {
  constructor(private readonly prisma: PrismaService) {}

  async findAll() {
    return this.prisma.activity.findMany({
      where: { isActive: true },
      include: { topics: true },
      take: 20,
    });
  }

  /**
   * Catálogo respeitando os interesses escolhidos do aluno.
   *
   * - `domains == null` (perfil legado sem interesses) → catálogo completo
   *   (comportamento anterior, backward-compatible).
   * - `domains` presente → apenas atividades cujo `contentDomain` está entre
   *   os domínios de interesse OU atividades genéricas (`contentDomain: null`,
   *   ex: trilha inicial [SEED]). Atividades de domínios NÃO escolhidos (ex:
   *   Health quando o aluno escolheu Sports) deixam de aparecer no catálogo.
   */
  async findAllForDomains(domains: string[] | null) {
    return this.prisma.activity.findMany({
      where: {
        isActive: true,
        ...(domains && domains.length > 0
          ? {
              OR: [{ contentDomain: { in: domains } }, { contentDomain: null }],
            }
          : {}),
      },
      include: { topics: true },
      orderBy: { createdAt: 'asc' },
      take: 20,
    });
  }

  async findById(id: string) {
    return this.prisma.activity.findUnique({
      where: { id },
      include: { topics: { orderBy: { sequence: 'asc' } } },
    });
  }
}
