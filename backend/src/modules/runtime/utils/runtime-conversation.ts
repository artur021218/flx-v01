import {
  buildFollowUpQuestion,
  extractElements,
  fallbackFollowUp,
  levelIndex,
  resolveImmersionTheme,
} from '../../activity/services/immersion.service';

/**
 * Runtime Conversacional Adaptativo V1 — reutiliza a capacidade contextual
 * ~da Immersion V1.2 (funções puras) sem duplicar lógica nem criar arquitetura
 * paralela.
 *
 * Funciona em camadas:
 *   1. Primeiro turno da sessão → `ActivityTopic.prompt` (autoridade do
 *      objetivo/tema/nível) — NUNCA substituído arbitrariamente.
 *   2. Turnos seguintes → `runtimeNextPrompt(...)`:
 *        - `extractElements(transcript_anterior)` (reuso);
 *        - se houver contexto → `buildFollowUpQuestion(...)` adaptado ao
 *          território da Activity (retomada da fala do aluno);
 *        - senão → fallback contextual do território (reuso de
 *          `fallbackFollowUp` com `variantSeed` determinístico);
 *   A pergunta inicial de repetições pode variar via `variantSeed` (mesma
 *   Activity + sessões distintas → formulações semanticamente equivalentes).
 *
 * Guards:
 *   - território semântico protegido pela `themeId` (contentDomain/title);
 *   - resposta fora do tema → fallback do próprio território (sem fugir).
 *   - nível CEFR respeitado via `levelIndex`.
 *
 * Tudo é função pura → determinístico para o mesmo seed.
 */

/** Perguntas iniciais semanticamente equivalentes por território (reformulações). */
const OPENING_REFORMULATIONS: Record<string, string[]> = {
  greetings: [
    'How do you usually greet someone for the first time?',
    'What do you say when you meet a new person?',
  ],
  dailyRoutine: [
    'What do you usually do to stay healthy?',
    'How do you take care of your health every day?',
  ],
};

export type RuntimeConversationInput = {
  /** Transcript do turno anterior (may be empty/curta/ruído). */
  latestStudentText: string;
  /** Território semântico (Activity.contentDomain/title). Ex.: 'health', 'greetings'. */
  themeId: string;
  level: string | null | undefined;
  /** Seed determinístico para variação de fallback / primeira pergunta. */
  variantSeed: string;
  /** Índice do turno (0 = primeira pergunta após o prompt inicial). */
  turnIndex: number;
};

/**
 * Primeira formulação (turno 1) para uma sessão. Varia por `variantSeed`
 * (repetições da mesma Activity → formulações diferentes), mantendo o mesmo
 * objetivo. Se o território for desconhecido, devolve o `prompt` original.
 */
export function runtimeOpeningPrompt(
  originalPrompt: string,
  themeId: string,
  variantSeed: string,
): string {
  if (!variantSeed) return originalPrompt;
  const bank = OPENING_REFORMULATIONS[themeId];
  // Território desconhecido → preserva o prompt original (não inventa reformulação).
  if (!bank) return originalPrompt;
  const candidates = [originalPrompt, ...bank];
  const hash = hashString(variantSeed);
  return candidates[hash % candidates.length];
}

function hashString(input: string): number {
  let h = 0;
  for (let i = 0; i < input.length; i += 1) {
    h = (h * 31 + input.charCodeAt(i)) >>> 0;
  }
  return h;
}

const TERRITORY_KEYWORDS: Record<string, RegExp> = {
  health:
    /health|gym|work|run|walk|exercise|food|sleep|routine|morning|doctor|fit|diet|pain|energy|sleep|meditat|yoga|run|swim|bike|walk|rest/i,
  greetings:
    /hello|name|meet|nice|family|friend|from|where|say hello|introduc|hi|morning|evening/i,
  dailyRoutine:
    /day|routine|morning|work|study|sleep|eat|drink|coffee|exercise|walk|home|family|friend|week|habit|afternoon|evening/i,
};

function mentionsTerritory(text: string, themeId: string): boolean {
  const normalized = text.toLowerCase();
  const re = TERRITORY_KEYWORDS[themeId] ?? TERRITORY_KEYWORDS.dailyRoutine;
  return re.test(normalized);
}

/**
 * Gera a próxima pergunta do Runtime a partir da fala do aluno.
 * Reutiliza `extractElements` + `buildFollowUpQuestion` + `fallbackFollowUp`.
 *
 * Guardrail de território: se a fala está fora do tema da Activity (ex.: "I
 * like chess." numa Activity de Health), NÃO usamos o contexto extraído —
 * voltamos ao fallback contextual do território, para nunca fugir do objetivo.
 */
export function runtimeNextPrompt(input: RuntimeConversationInput): string {
  const el = extractElements(input.latestStudentText);
  const territoryMention = mentionsTerritory(
    input.latestStudentText,
    input.themeId,
  );

  // Sem conteúdo OU fora do território → fallback contextual do tema.
  if (!el.hasContent || !territoryMention) {
    return fallbackFollowUp(input.themeId, input.turnIndex);
  }

  // Reuso: follow-up da Immersion, mas com território = Activity.
  return buildFollowUpQuestion({
    latestStudentText: input.latestStudentText,
    themeId: input.themeId,
    level: input.level,
    turnIndex: input.turnIndex,
  });
}

export { levelIndex };