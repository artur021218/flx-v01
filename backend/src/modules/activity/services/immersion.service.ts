import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../../core/database/prisma';

/**
 * Immersion V1.2 — conversação contextual adaptativa.
 *
 * Capacidade única (A1–C2): a experiência é construída a partir da PRIMEIRA
 * produção do aluno (micro-história + pergunta de ponte) e, depois, cada
 * resposta do aluno gera a PRÓXIMA pergunta (encadeamento conversacional).
 *
 * Princípios (spec oficial):
 *   - Immersion NÃO é quiz: nunca se pergunta "o que aconteceu na história";
 *   - a história é contexto compartilhado que devolve a conversa para o aluno;
 *   - reformular + acrescentar + perguntar; NÃO corrigir a conversa;
 *   - perguntas abertas; fallback contextual quando a resposta é curta;
 *   - variação entre repetições vem da produção do aluno (não de banco fixo);
 *   - nível adapta complexidade (e a narração ~10% mais lenta em A1/A2);
 *   - reuso máximo: mesmo endpoint/serviço/provider/screen da Immersion V1;
 *   - REINFORCE/CONTINUE/ADVANCE, CompetencyProgress e computeCompetencyIndex
 *     NÃO são tocados aqui.
 *
 * O serviço permanece READ-ONLY para a sessão; o encadeamento é uma função
 * pura (determinística) — sem novo provider/tabela/migration.
 */

export interface CompetencySignals {
  fluency?: number | null;
  vocabulary?: number | null;
  grammar?: number | null;
  pronunciation?: number | null;
}

export interface ImmersionContentInput {
  level: string | null | undefined;
  theme: string | null | undefined;
  /** Produção real do aluno na tentativa 1 (nunca dado inventado). */
  firstProduction: string;
  competencySignals: CompetencySignals;
  narrationAudioUrl?: string | null;
  /** Semente determinística p/ variação de fallback (ex.: sessionId). */
  variantSeed?: string | null;
}

export interface ImmersionExperience {
  themeId: string;
  level: string;
  narration: string;
  narrationAudioUrl: string | null;
  /** prompts[0] === bridgePrompt; demais são fallback de encadeamento. */
  prompts: string[];
  bridgePrompt: string;
  tip: string | null;
}

export interface ConversationTurnResult {
  prompt: string;
  turn: number;
}

// ─────────────────────────────────────────────────────────────────────────
// Catálogo de conteúdo do SISTEMA (nunca dados do usuário). Usado como
// FALLBACK quando a produção não fornece elementos. Uma única capacidade.
// ─────────────────────────────────────────────────────────────────────────

const DEFAULT_STORIES: Record<string, string[]> = {
  greetings: [
    'Hello! My name is Tom. I live in a small city near the sea. Last week, a new neighbor moved in. Her name is Anna. We met at the door. I said, "Hello, my name is Tom. Nice to meet you." She smiled and said, "Nice to meet you too." Now we say hello every morning. Yesterday, Anna invited me for coffee at her house. It was a nice day.',
    'My name is Emma. I moved to a new city last month. On the first day, my neighbor came to my door. She said, "Hello! Welcome to the building." We talked for a few minutes. Now we say hello every morning. Last weekend, she invited me to her place for tea. It was really nice to feel welcome.',
  ],
  dailyRoutine: [
    'My name is Mia. I live with my family in a small house. Every day, I wake up early, drink coffee and go to work. In the evening, I like to cook dinner and talk with my family. Yesterday was different: an old friend called me. We talked for one hour. It was great to hear her voice.',
    'My name is Leo. Most days are the same for me. I wake up, have breakfast and start work. In the evening, I like to read or watch something. Last week, my sister visited me. We cooked dinner and talked for hours. It reminded me how much I enjoy being with people.',
  ],
};

const FALLBACK_BRIDGES: Record<string, string[]> = {
  greetings: [
    'How about you? Where are you from?',
    'Do you like meeting new people? Why?',
  ],
  dailyRoutine: [
    'How about you? What do you do every day?',
    'What does your day look like? Tell me about it.',
  ],
};

const FALLBACK_CHAINED: Record<string, string[]> = {
  greetings: [
    'Do you enjoy meeting new people? Why?',
    'How do you usually start a conversation with someone you just met?',
  ],
  dailyRoutine: [
    'What part of your day do you enjoy the most?',
    'Is there something in your routine you would like to change? Tell me about it.',
  ],
};
// ─────────────────────────────────────────────────────────────────────────
// Extração determinística de elementos da produção do aluno
// ─────────────────────────────────────────────────────────────────────────

export interface ExtractedElements {
  hasContent: boolean;
  /** Trecho-núcleo (ex.: "i walk every morning with my wife"). */
  anchor: string | null;
  action: string | null;
  frequency: string | null;
  companion: string | null;
  location: string | null;
  busy: boolean;
}

const ACTION_VERBS = new Set([
  'walk', 'run', 'exercise', 'swim', 'ride', 'work', 'study', 'read',
  'cook', 'play', 'drive', 'travel', 'sleep', 'wake', 'go', 'come',
  'eat', 'drink', 'practice', 'train', 'meet', 'talk', 'watch', 'listen',
  'help', 'shop', 'clean', 'take', 'make', 'do', 'have', 'like', 'prefer',
  'enjoy', 'want', 'need', 'try', 'jog', 'cycle', 'stretch', 'meditate',
]);

const LOCATION_WORDS = new Set([
  'gym', 'park', 'house', 'home', 'office', 'work', 'school', 'beach',
  'pool', 'street', 'neighborhood', 'city', 'garden', 'track', 'studio',
]);

const FREQUENCY_RE =
  /(every (?:day|morning|afternoon|evening|night|week|weekend|Sunday|Monday|Tuesday|Wednesday|Thursday|Friday|Saturday))|((?:once|twice|\d+|a few) times a (?:day|week|month|year))|(usually|always|often|sometimes|never|rarely)/i;

const COMPANION_RE =
  /(with my (?:wife|husband|partner|family|kids|children|son|daughter|friend|friends|roommate|brother|sister|dog|cat|parents))|(alone|by myself)/i;

const BUSY_RE =
  /(no time|too busy|i'm busy|i am busy|don't have time|do not have time|not enough time)/i;

export function extractElements(text: string): ExtractedElements {
  if (!text || text.trim().length === 0) return emptyElements();
  const normalized = text.trim();

  const busy = BUSY_RE.test(normalized);
  const frequency = normalized.match(FREQUENCY_RE)?.[0]?.toLowerCase() ?? null;
  const companion = normalized.match(COMPANION_RE)?.[0]?.toLowerCase() ?? null;
  const location = pickLocation(normalized);

  let anchor: string | null = null;
  let action: string | null = null;
  const sentences = normalized
    .split(/[.!?]+/)
    .map((s) => s.trim())
    .filter((s) => s.length > 0);
  for (const sentence of sentences) {
    const found = findActionAnchor(sentence);
    if (found) {
      anchor = found.anchor;
      action = found.action;
      break;
    }
  }

  const hasContent = Boolean(anchor || busy || frequency || companion);
  return { hasContent, anchor, action, frequency, companion, location, busy };
}

function emptyElements(): ExtractedElements {
  return {
    hasContent: false,
    anchor: null,
    action: null,
    frequency: null,
    companion: null,
    location: null,
    busy: false,
  };
}

function pickLocation(text: string): string | null {
  const match = text.match(
    /\b(?:near|at|in|to|around)\s+(?:the\s+|my\s+|our\s+)?([a-z]+)\b/i,
  );
  if (!match) return null;
  const word = match[1].toLowerCase();
  return LOCATION_WORDS.has(word) ? word : null;
}

function findActionAnchor(sentence: string): { anchor: string; action: string } | null {
  const words = sentence
    .toLowerCase()
    .replace(/[^a-z' ]/g, ' ')
    .split(/\s+/)
    .filter(Boolean);
  for (let i = 0; i < words.length; i++) {
    const verb = words[i].replace(/['’]s$/, '');
    if (ACTION_VERBS.has(verb)) {
      const from = Math.max(0, i - 1);
      const clause = words.slice(from, Math.min(words.length, from + 12)).join(' ');
      return { anchor: clause, action: verb };
    }
  }
  return null;
}
// ─────────────────────────────────────────────────────────────────────────
// Adaptação ao nível (níveis CEFR — uma única capacidade)
// ─────────────────────────────────────────────────────────────────────────

const LEVELS = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

export function levelIndex(level: string | null | undefined): number {
  const idx = LEVELS.indexOf((level ?? 'A1').toUpperCase());
  return idx < 0 ? 0 : idx;
}

const NAMES = ['Mia', 'Anna', 'Nora', 'Emma', 'Lina', 'Sara', 'Julia', 'Lily'];

export function hashId(input: string): number {
  let h = 0;
  for (let i = 0; i < input.length; i += 1) {
    h = (h * 31 + input.charCodeAt(i)) >>> 0;
  }
  return h;
}

function pickName(seed: string): string {
  return NAMES[hashId(seed) % NAMES.length];
}

function pickBySeed<T>(arr: T[], seed: string): T {
  return arr[hashId(seed) % arr.length];
}

const IRREGULAR_THIRD_PERSON: Record<string, string> = {
  have: 'has',
  do: 'does',
  go: 'goes',
  study: 'studies',
  watch: 'watches',
  relax: 'relaxes',
  fix: 'fixes',
  wash: 'washes',
  pass: 'passes',
  try: 'tries',
  carry: 'carries',
};

export function conjugateThirdPerson(verb: string): string {
  const v = verb.toLowerCase();
  if (IRREGULAR_THIRD_PERSON[v]) return IRREGULAR_THIRD_PERSON[v];
  if (/(s|ss|sh|ch|x|z|o)$/.test(v)) return `${v}es`;
  if (/[^aeiou]y$/.test(v)) return `${v.slice(0, -1)}ies`;
  return `${v}s`;
}

/** Converte o trecho-núcleo para retomada em 2ª pessoa ("I walk..." → "you walk..."). */
export function toYouClause(anchor: string): string {
  return anchor
    .replace(/^i\s+/i, '')
    .replace(/\bi'm\b/gi, "you're")
    .replace(/\bi am\b/gi, 'you are')
    .replace(/\bi\b/gi, 'you')
    .replace(/\bmy\b/gi, 'your')
    .replace(/\.+$/g, '')
    .trim();
}

export function conjugateThirdPersonVerbPhrase(
  verb: string,
  frequency: string | null,
): string {
  return `${conjugateThirdPerson(verb)}${frequency ? ` ${frequency}` : ' every day'}`;
}

export function buildAdaptiveStory(
  el: ExtractedElements,
  level: string | null | undefined,
  seed: string,
): string {
  const low = levelIndex(level) <= 1;
  const action = el.action ?? 'exercise';
  const verbPhrase = conjugateThirdPersonVerbPhrase(action, el.frequency);
  const name = pickName(seed);

  if (el.busy) {
    return low
      ? [
          `${name} is very busy.`,
          'She found ten minutes in the morning.',
          `She ${verbPhrase}.`,
          'It makes her day better.',
        ].join('\n')
      : [
          `${name} has a busy week, so she made time for a short moment to herself.`,
          `She ${verbPhrase} before breakfast.`,
          'She says even ten minutes helps her think clearly.',
          'It became a small habit that changes her whole day.',
        ].join('\n');
  }

  return low
    ? [
        `${name} gets up early.`,
        `She ${verbPhrase}.`,
        'It helps her feel good.',
        'Then she has coffee and starts her day.',
      ].join('\n')
    : [
        `${name} starts her day with a quiet moment.`,
        `She ${verbPhrase} before anything else.`,
        'She says it gives her more energy and a clearer mind.',
        'After that, she has coffee and plans her morning.',
      ].join('\n');
}

export function pickFallbackStory(themeId: string, seed: string): string {
  const bank = DEFAULT_STORIES[themeId] ?? DEFAULT_STORIES.dailyRoutine;
  return pickBySeed(bank, seed);
}
export function fallbackFollowUp(themeId: string, turnIndex: number): string {
  const bank = FALLBACK_CHAINED[themeId] ?? FALLBACK_CHAINED.dailyRoutine;
  return bank[turnIndex % bank.length];
}

export function buildBridgeQuestion(
  el: ExtractedElements,
  themeId: string,
  level: string | null | undefined,
  seed: string,
): string {
  const name = pickName(seed);
  if (!el.hasContent) {
    return pickBySeed(
      FALLBACK_BRIDGES[themeId] ?? FALLBACK_BRIDGES.dailyRoutine,
      seed,
    );
  }
  const low = levelIndex(level) <= 1;
  const action = el.action ?? 'exercise';
  const verbPhrase = conjugateThirdPersonVerbPhrase(action, el.frequency);
  const opened = low
    ? 'How about you? What do you do?'
    : 'How about you? What is different in your routine?';
  return `${name} ${verbPhrase}. ${opened}`;
}

function locationPhrase(location: string): string {
  if (location === 'home' || location === 'work' || location === 'school') {
    return location;
  }
  return `the ${location}`;
}

/** Reformular + acrescentar + perguntar, a partir do elemento do aluno. */
export function buildFollowUpQuestion(input: {
  latestStudentText: string;
  themeId: string;
  level: string | null | undefined;
  turnIndex: number;
}): string {
  const el = extractElements(input.latestStudentText);
  if (!el.hasContent) return fallbackFollowUp(input.themeId, input.turnIndex);

  const connector = ['That’s great.', 'Nice.', 'Good to know.'][input.turnIndex % 3];

  if (el.busy) {
    return `You said your week is quite full. ${connector} What helps you find a little time for yourself?`;
  }

  const action = el.action ?? 'exercise';
  const recap = el.anchor
    ? `You ${toYouClause(el.anchor)}.`
    : `You mentioned ${el.frequency ?? el.companion ?? action}.`;

  const significantCompanion =
    el.companion && el.companion !== 'alone' && el.companion !== 'by myself';

  let question: string;
  if (significantCompanion) {
    question = `Do you prefer doing it ${el.companion!.replace('with my', 'with your')} or by yourself?`;
  } else if (el.location) {
    question = `What do you like most about ${locationPhrase(el.location)}?`;
  } else if (el.frequency) {
    question =
      levelIndex(input.level) <= 1
        ? `Does ${el.frequency} help you feel good?`
        : `How does ${el.frequency} fit into the rest of your day?`;
  } else {
    question = `What do you enjoy most about ${action}?`;
  }

  return `${recap} ${connector} ${question}`;
}

// ─────────────────────────────────────────────────────────────────────────
// Dicas naturais, curtas e contextuais (máximo 1 por experiência). Sem jargão.
// ─────────────────────────────────────────────────────────────────────────

const TIPS_BY_SIGNAL: Array<{ test: (s: CompetencySignals) => boolean; tip: string }> = [
  {
    test: (s) => s.vocabulary != null && s.vocabulary < 60,
    tip:
      "Para falar de onde você é, algumas palavras ajudam: 'city', 'from', 'near'. Tente usá-las na conversa.",
  },
  {
    test: (s) => s.fluency != null && s.fluency < 60,
    tip:
      'Fale em frases curtas e simples — isso já é conversar. Não se preocupe em falar perfeito.',
  },
];

const DEFAULT_TIP =
  'Ótimo! Agora tente acrescentar UMA frase a mais do que você diria normalmente.';

export function selectImmersionTip(signals: CompetencySignals): string {
  for (const entry of TIPS_BY_SIGNAL) {
    if (entry.test(signals)) return entry.tip;
  }
  return DEFAULT_TIP;
}

export function resolveImmersionTheme(theme: string | null | undefined): string {
  if (theme && /greet/i.test(theme)) return 'greetings';
  return 'dailyRoutine';
}

/** Função pura e determinística que monta a experiência de Immersion V1.2. */
export function buildImmersionContent(
  input: ImmersionContentInput,
): ImmersionExperience {
  const themeId = resolveImmersionTheme(input.theme);
  const seed =
    input.variantSeed && input.variantSeed.trim() !== ''
      ? input.variantSeed
      : input.firstProduction || 'immersion';

  const elements = extractElements(input.firstProduction);
  const narration = elements.hasContent
    ? buildAdaptiveStory(elements, input.level, seed)
    : pickFallbackStory(themeId, seed);
  const bridgePrompt = buildBridgeQuestion(elements, themeId, input.level, seed);
  const prompts = [
    bridgePrompt,
    ...(FALLBACK_CHAINED[themeId] ?? FALLBACK_CHAINED.dailyRoutine),
  ];

  return {
    themeId,
    level: input.level ?? 'A1',
    narration,
    narrationAudioUrl: input.narrationAudioUrl ?? null,
    prompts,
    bridgePrompt,
    tip: selectImmersionTip(input.competencySignals),
  };
}
@Injectable()
export class ImmersionService {
  constructor(private readonly prisma: PrismaService) {}

  private async getSessionContext(sessionId: string) {
    const session = await this.prisma.activitySession.findUnique({
      where: { id: sessionId },
      include: { activity: true },
    });
    if (!session) throw new NotFoundException('Session not found');

    let level: string | null = null;
    if (session.activity?.courseId) {
      const course = await this.prisma.course.findUnique({
        where: { id: session.activity.courseId },
      });
      level = course?.level ?? null;
    }

    return {
      session,
      level,
      themeId: resolveImmersionTheme(session.activity?.title ?? null),
    };
  }

  /**
   * Monta a experiência para uma sessão concluída (Tentativa 1). Read-only.
   * A micro-história é adaptativa (primeira produção do aluno) e orienta a
   * pergunta de ponte. Retorna também a produção real usada como fonte.
   */
  async getForSession(sessionId: string) {
    const session = await this.prisma.activitySession.findUnique({
      where: { id: sessionId },
      include: {
        activity: { include: { topics: { orderBy: { sequence: 'asc' } } } },
      },
    });
    if (!session) throw new NotFoundException('Session not found');

    const activity = session.activity;
    const topics = activity?.topics ?? [];

    const [assessment, attempts] = await Promise.all([
      this.prisma.runtimeAssessment.findFirst({
        where: { sessionId },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.runtimeAttempt.findMany({
        where: { sessionId },
        orderBy: { createdAt: 'asc' },
      }),
    ]);

    const firstProduction = (attempts ?? [])
      .map((attempt) => attempt.transcript ?? '')
      .filter((transcript) => transcript.trim().length > 0)
      .join(' ');

    let level: string | null = null;
    if (activity?.courseId) {
      const course = await this.prisma.course.findUnique({
        where: { id: activity.courseId },
      });
      level = course?.level ?? null;
    }

    const content = buildImmersionContent({
      level,
      theme: activity?.title ?? null,
      firstProduction,
      competencySignals: {
        fluency: assessment?.fluencyScore ?? null,
        vocabulary: assessment?.vocabularyScore ?? null,
        grammar: assessment?.grammarScore ?? null,
        pronunciation: assessment?.pronunciationScore ?? null,
      },
      narrationAudioUrl: topics[0]?.audioUrl ?? null,
      variantSeed: sessionId,
    });

    return {
      sessionId,
      activityId: session.activityId,
      topicId: topics[0]?.id ?? null,
      theme: content.themeId,
      level: content.level,
      narration: content.narration,
      narrationAudioUrl: content.narrationAudioUrl,
      prompts: content.prompts,
      bridgePrompt: content.bridgePrompt,
      tip: content.tip,
      firstProduction,
    };
  }

  /**
   * V1.2 — encadeamento conversacional. A partir da resposta mais recente do
   * aluno, devolve a próxima pergunta (contexto + nível da sessão). Stateless:
   * recebe apenas a última fala e o índice do turno. Fallback contextual se a
   * resposta não fornecer elementos utilizáveis.
   */
  async getNextTurn(
    sessionId: string,
    studentText: string,
    turnIndex = 0,
  ): Promise<ConversationTurnResult> {
    const ctx = await this.getSessionContext(sessionId);
    const prompt = buildFollowUpQuestion({
      latestStudentText: studentText,
      themeId: ctx.themeId,
      level: ctx.level,
      turnIndex,
    });
    return { prompt, turn: turnIndex + 1 };
  }
}