/**
 * Normalização de interesses de onboarding (fl_profile.interests) para
 * content domains canônicos (snake_case) usados por `Activity.contentDomain`.
 *
 * Fonte única dos labels: steps/interests_step.dart (mobile) — valores como
 * "Esportes", "Tecnologia", ... Entradas em maiúsculas/minúsculas são
 * normalizadas; acentos são preservados (as keys incluem tildes).
 */

/** Mapeo canónico de label de interesse -> contentDomain (lowercased). */
export const INTEREST_TO_CONTENT_DOMAIN: Record<string, string> = {
  'esportes': 'sports',
  'sports': 'sports',
  'tecnologia': 'technology',
  'technology': 'technology',
  'negócios': 'business',
  'negocios': 'business',
  'business': 'business',
  'viagens': 'travel',
  'travel': 'travel',
  'cultura': 'culture',
  'culture': 'culture',
  'ciência': 'science',
  'ciencia': 'science',
  'science': 'science',
  'saúde': 'health',
  'salud': 'health',
  'health': 'health',
  'entretenimiento': 'entertainment',
  'entretenimento': 'entertainment',
  'entertainment': 'entertainment',
};

/**
 * Normaliza um único interesse em content domain canónico.
 * - trim + toLowerCase para casar o mapa.
 * - Retorna o domain (ex: 'sports').
 * - `null`/string vazia/value não reconhecido -> `null`.
 */
export function normalizeInterest(interest: string): string | null {
  if (typeof interest !== 'string') return null;
  const key = interest.trim().toLocaleLowerCase();
  if (!key) return null;
  return INTEREST_TO_CONTENT_DOMAIN[key] ?? null;
}

/**
 * Converte `profile.interests` (Json do Prisma) a content domains únicos.
 * - Não é array (undefined/null/objeto/string) -> `null` (comportamento legado).
 * - Array vazio ou sem valores reconhecidos -> `null`.
 * - Retorna array sem duplicados preservando ordem; só domains canónicos.
 */
export function resolveInterestDomains(interests: unknown): string[] | null {
  if (!Array.isArray(interests)) return null;
  const domains = interests
    .filter((item): item is string => typeof item === 'string')
    .map(normalizeInterest)
    .filter((domain): domain is string => domain !== null);
  return domains.length > 0 ? [...new Set(domains)] : null;
}