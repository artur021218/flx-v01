import { Injectable } from '@nestjs/common';
import { LanguagesRepository } from '../repositories/languages.repository';

/// Catálogo de idiomas + variantes (fonte de verdade). Exposição para o
/// mobile (combo idioma + variante) e resolução de variantes válidas.
@Injectable()
export class LanguagesService {
  constructor(private readonly languagesRepository: LanguagesRepository) {}

  async list() {
    const languages = await this.languagesRepository.listWithVariants();
    return languages.map((language) => ({
      code: language.code,
      name: language.name,
      nativeName: language.nativeName,
      variants: language.variants.map((v) => ({
        code: v.code,
        name: v.name,
        nativeName: v.nativeName,
        isDefault: v.isDefault,
      })),
    }));
  }

  /// Resolve a variante efetiva de um idioma. Regra de compatibilidade:
  /// usuário antigo sem variante → usa a variante padrão do idioma (quando existe).
  async resolveVariant(languageValue: string | null, variantValue: string | null): Promise<string | null> {
    const language = await this.languagesRepository.findByCodeOrName(languageValue ?? '');
    if (!language) return variantValue;

    // Variante explícita que pertence ao idioma → preserva.
    if (variantValue) {
      const variant = await this.languagesRepository.findVariant(language.id, variantValue);
      if (variant) return variant.code;
    }

    // Variante padrão do idioma (compat usuários antigos).
    const fallback = await this.languagesRepository.findDefaultVariant(language.id);
    return fallback?.code ?? variantValue ?? null;
  }

  /// Valida no catálogo: idioma deve existir; variante (se presente) deve
  /// pertencer ao idioma. Devolve variante efetiva já resolvida.
  async validateAndResolve(
    languageValue: string | null,
    variantValue: string | null,
  ): Promise<{ language: string; variant: string | null } | null> {
    const language = await this.languagesRepository.findByCodeOrName(languageValue ?? '');
    if (!language) return null;

    let variantCode: string | null = null;
    if (variantValue) {
      const variant = await this.languagesRepository.findVariant(language.id, variantValue);
      if (!variant) return null;
      variantCode = variant.code;
    } else {
      variantCode = (await this.languagesRepository.findDefaultVariant(language.id))?.code ?? null;
    }

    return { language: language.code, variant: variantCode };
  }
}