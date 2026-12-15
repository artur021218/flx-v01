import { PrismaClient } from '@prisma/client';

export async function seedLanguages(prisma: PrismaClient) {
  const languages = [
    {
      code: 'en',
      name: 'English',
      nativeName: 'English',
    },
    {
      code: 'pt',
      name: 'Portuguese',
      nativeName: 'Português',
    },
    {
      code: 'fr',
      name: 'French',
      nativeName: 'Français',
    },
    {
      code: 'de',
      name: 'German',
      nativeName: 'Deutsch',
    },
    {
      code: 'es',
      name: 'Spanish',
      nativeName: 'Español',
    },
    {
      code: 'it',
      name: 'Italian',
      nativeName: 'Italiano',
    },
  ];

  for (const language of languages) {
    await prisma.language.upsert({
      where: { code: language.code },
      update: {},
      create: language,
    });
  }

  await seedLanguageVariants(prisma);

  console.log('✅ Languages seeded');
}

/// Variantes por idioma. Código `<lang>-STD` = variante padrão (default).
/// A demanda explicita apenas variantes regionais para Português e Inglês;
/// os demais idiomas do catálogo recebem ONLY a variante padrão.
async function seedLanguageVariants(prisma: PrismaClient) {
  const variants: Record<string, { code: string; name: string; nativeName: string; isDefault: boolean }[]> =
    {
      pt: [
        { code: 'pt-STD', name: 'Portuguese Standard', nativeName: 'Português Padrão', isDefault: true },
        { code: 'pt-PT', name: 'Portugal', nativeName: 'Portugal', isDefault: false },
        { code: 'pt-BR', name: 'Brazil', nativeName: 'Brasil', isDefault: false },
        { code: 'pt-AO', name: 'Angola', nativeName: 'Angola', isDefault: false },
      ],
      en: [{ code: 'en-STD', name: 'English Standard', nativeName: 'English Standard', isDefault: true }],
      es: [{ code: 'es-STD', name: 'Spanish Standard', nativeName: 'Español Estándar', isDefault: true }],
      fr: [{ code: 'fr-STD', name: 'French Standard', nativeName: 'Français Standard', isDefault: true }],
      de: [{ code: 'de-STD', name: 'German Standard', nativeName: 'Deutsch Standard', isDefault: true }],
      it: [{ code: 'it-STD', name: 'Italian Standard', nativeName: 'Italiano Standard', isDefault: true }],
    };

  for (const languageCode of Object.keys(variants)) {
    const language = await prisma.language.findUnique({ where: { code: languageCode } });
    if (!language) continue;

    for (const variant of variants[languageCode]) {
      await prisma.languageVariant.upsert({
        where: { languageId_code: { languageId: language.id, code: variant.code } },
        update: {},
        create: {
          languageId: language.id,
          code: variant.code,
          name: variant.name,
          nativeName: variant.nativeName,
          isDefault: variant.isDefault,
        },
      });
    }
  }

  console.log('✅ Language variants seeded');
}