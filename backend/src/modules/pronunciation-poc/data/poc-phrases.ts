export type PocDomain = 'sports' | 'travel';

/**
 * Frases do POC (controladas — NÃO geradas por LLM).
 *
 * O objetivo deste POC é avaliar
 *   REFERENCE TEXT + ÁUDIO REAL + VARIANTE/LOCALE.
 * Frases são naturais e gramaticalmente corretas, em A1/A2.
 *
 * Referência arquitetural: no futuro `PronunciationPhrase` não será presa a
 * uma tela de "teste de pronúncia" — poderá ser usada por Immersion,
 * exercícios, revisão, conversação e atividades de pronúncia.
 */
export interface PocPhrase {
  id: string;
  text: string;
  domain: PocDomain;
  cefrLevel: 'A1' | 'A2';
  language: 'en';
  variants: readonly ['en-US', 'en-GB'];
}

export const POC_PHRASES: readonly PocPhrase[] = [
  // ── SPORTS ──────────────────────────────────────────────
  {
    id: 'sports-01',
    text: 'I play football on weekends.',
    domain: 'sports',
    cefrLevel: 'A1',
    language: 'en',
    variants: ['en-US', 'en-GB'],
  },
  {
    id: 'sports-02',
    text: 'My favorite sport is football.',
    domain: 'sports',
    cefrLevel: 'A1',
    language: 'en',
    variants: ['en-US', 'en-GB'],
  },
  {
    id: 'sports-03',
    text: 'I usually watch football with my friends.',
    domain: 'sports',
    cefrLevel: 'A2',
    language: 'en',
    variants: ['en-US', 'en-GB'],
  },
  {
    id: 'sports-04',
    text: 'I go to the gym after work.',
    domain: 'sports',
    cefrLevel: 'A1',
    language: 'en',
    variants: ['en-US', 'en-GB'],
  },
  {
    id: 'sports-05',
    text: 'I like playing tennis in the summer.',
    domain: 'sports',
    cefrLevel: 'A1',
    language: 'en',
    variants: ['en-US', 'en-GB'],
  },
  // ── TRAVEL ──────────────────────────────────────────────
  {
    id: 'travel-01',
    text: 'I like traveling with my family.',
    domain: 'travel',
    cefrLevel: 'A1',
    language: 'en',
    variants: ['en-US', 'en-GB'],
  },
  {
    id: 'travel-02',
    text: 'I usually travel in the summer.',
    domain: 'travel',
    cefrLevel: 'A1',
    language: 'en',
    variants: ['en-US', 'en-GB'],
  },
  {
    id: 'travel-03',
    text: 'I want to visit the United States.',
    domain: 'travel',
    cefrLevel: 'A2',
    language: 'en',
    variants: ['en-US', 'en-GB'],
  },
  {
    id: 'travel-04',
    text: 'I go to the airport early in the morning.',
    domain: 'travel',
    cefrLevel: 'A2',
    language: 'en',
    variants: ['en-US', 'en-GB'],
  },
  {
    id: 'travel-05',
    text: 'I enjoy visiting new places.',
    domain: 'travel',
    cefrLevel: 'A1',
    language: 'en',
    variants: ['en-US', 'en-GB'],
  },
];

export const POC_VARIANTS = ['en-US', 'en-GB'] as const;

export function findPocPhrase(id: string): PocPhrase | undefined {
  return POC_PHRASES.find((phrase) => phrase.id === id);
}
