import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class LanguagesRepository {
  constructor(private readonly prisma: PrismaService) {}

  /// Legacy PT display names -> canonical catalog code. Without this bridge,
  /// persisted values like 'Inglês'/'Alemão' would fail catalog validation.
  /// Lookup happens on the diacritic-free folded form (no non-ASCII literals).
  private static readonly PT_NAME_ALIASES: Record<string, string> = {
    portugues: 'pt',
    ingles: 'en',
    espanhol: 'es',
    frances: 'fr',
    alemao: 'de',
    italiano: 'it',
  };

  async listWithVariants() {
    return this.prisma.language.findMany({
      where: { isActive: true },
      orderBy: { code: 'asc' },
      include: {
        variants: {
          where: { isActive: true },
          orderBy: [{ isDefault: 'desc' }, { code: 'asc' }],
        },
      },
    });
  }

  async findByCodeOrName(value: string) {
    if (!value) return null;
    const folded = value
      .trim()
      .toLowerCase()
      .normalize('NFD')
      .split('')
      .filter((c) => c.charCodeAt(0) < 0x0300 || c.charCodeAt(0) > 0x036f)
      .join('');
    const aliasCode = LanguagesRepository.PT_NAME_ALIASES[folded] ?? null;
    return this.prisma.language.findFirst({
      where: {
        OR: [
          { code: { equals: value, mode: 'insensitive' } },
          { name: { equals: value, mode: 'insensitive' } },
          { nativeName: { equals: value, mode: 'insensitive' } },
          ...(aliasCode ? [{ code: aliasCode }] : []),
        ],
      },
    });
  }

  async findVariant(languageId: string, code: string) {
    if (!code) return null;
    return this.prisma.languageVariant.findFirst({
      where: { languageId, code, isActive: true },
    });
  }

  async findDefaultVariant(languageId: string) {
    return this.prisma.languageVariant.findFirst({
      where: { languageId, isActive: true, isDefault: true },
    });
  }
}