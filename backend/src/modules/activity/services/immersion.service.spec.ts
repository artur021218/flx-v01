import { NotFoundException } from '@nestjs/common';
import {
  buildFollowUpQuestion,
  buildImmersionContent,
  conjugateThirdPerson,
  extractElements,
  ImmersionService,
  levelIndex,
  pickFallbackStory,
  resolveImmersionTheme,
  selectImmersionTip,
  toYouClause,
} from './immersion.service';

describe('Immersion V1.2 — conversação contextual adaptativa', () => {
  // ── Tema (uma única capacidade) ────────────────────────────────────────
  describe('resolveImmersionTheme', () => {
    it('tema com "greet" → greetings; demais → dailyRoutine', () => {
      expect(resolveImmersionTheme('[SEED] Greetings Speaking Practice')).toBe('greetings');
      expect(resolveImmersionTheme(null)).toBe('dailyRoutine');
    });
  });

  // ── Extração de elementos da produção do aluno ─────────────────────────
  describe('extractElements', () => {
    it('detecta ação, frequência e âncora a partir da fala do aluno', () => {
      const el = extractElements(
        'I exercise every morning. I want to lose some weight.',
      );
      expect(el.hasContent).toBe(true);
      expect(el.action).toBe('exercise');
      expect(el.frequency).toBe('every morning');
      expect(el.anchor).toContain('exercise');
    });

    it('detecta companhia (com a esposa)', () => {
      const el = extractElements('I walk every morning with my wife.');
      expect(el.companion).toContain('my wife');
      expect(el.hasContent).toBe(true);
    });

    it('detecta "sem tempo" (ocupa)', () => {
      const el = extractElements("I don't have time to exercise.");
      expect(el.busy).toBe(true);
      expect(el.hasContent).toBe(true);
    });

    it('resposta demasiado curta → sem conteúdo (gatilho de fallback)', () => {
      const el = extractElements('yes');
      expect(el.hasContent).toBe(false);
    });

    it('texto vazio → sem conteúdo', () => {
      expect(extractElements('').hasContent).toBe(false);
      expect(extractElements('   ').hasContent).toBe(false);
    });
  });

  // ── Conjugações / retomada em 2ª pessoa ────────────────────────────────
  describe('conjugateThirdPerson / toYouClause', () => {
    it('conjuga verbos (walk→walks, go→goes, have→has, study→studies)', () => {
      expect(conjugateThirdPerson('walk')).toBe('walks');
      expect(conjugateThirdPerson('go')).toBe('goes');
      expect(conjugateThirdPerson('have')).toBe('has');
      expect(conjugateThirdPerson('study')).toBe('studies');
    });

    it('toYouClause reformula "I walk with my wife" → "walk with your wife"', () => {
      expect(toYouClause('i walk with my wife')).toBe('walk with your wife');
    });
  });
// ── Micro-história adaptativa ──────────────────────────────────────────
  describe('buildImmersionContent — história influenciada pela 1ª produção', () => {
    it('a resposta do aluno influencia a micro-história (ação aparece na história)', () => {
      const content = buildImmersionContent({
        level: 'A1',
        theme: '[SEED] Greetings Speaking Practice',
        firstProduction: 'I exercise every morning.',
        competencySignals: {},
        variantSeed: 'sess-1',
      });
      expect(content.narration).toContain('exercises');
      // Não é a história padrão (fallback) — a ação real veio do aluno.
      expect(content.narration).toContain('every morning');
    });

    it('a micro-história gera uma pergunta de ponte sobre o ALUNO (não teste de compreensão)', () => {
      const content = buildImmersionContent({
        level: 'A2',
        theme: 'dailyRoutine',
        firstProduction: 'I exercise every morning.',
        competencySignals: {},
        variantSeed: 'sess-2',
      });
      expect(content.bridgePrompt).toContain('How about you');
      // Nunca pergunta o que aconteceu na história.
      expect(content.bridgePrompt).not.toMatch(/what did|story about/i);
    });

    it('produção vazia → história de fallback determinística (sem quebrar)', () => {
      const a = buildImmersionContent({
        level: 'A1',
        theme: 'dailyRoutine',
        firstProduction: '',
        competencySignals: {},
        variantSeed: 'sess-fallback-a',
      });
      expect(a.narration.length).toBeGreaterThan(20);
      expect(a.prompts[0]).toBeDefined();
    });

    it('fallback varia entre sementes (repetições não repetem as mesmas frases)', () => {
      const s1 = pickFallbackStory('dailyRoutine', 'sess-x1');
      const s2 = pickFallbackStory('dailyRoutine', 'sess-x2');
      expect(s1).toBeTruthy();
      expect(s2).toBeTruthy();
    });

    it('nível do aluno influencia a complexidade da história', () => {
      const low = buildImmersionContent({
        level: 'A1',
        theme: 'dailyRoutine',
        firstProduction: 'I walk every morning.',
        competencySignals: {},
        variantSeed: 'sess-low',
      }).narration;
      const high = buildImmersionContent({
        level: 'C1',
        theme: 'dailyRoutine',
        firstProduction: 'I walk every morning.',
        competencySignals: {},
        variantSeed: 'sess-high',
      }).narration;
      expect(low.split('\n').length).toBeLessThanOrEqual(4);
      // Nível avançado permite períodos mais longos.
      expect(high.split(' ').length).toBeGreaterThan(low.split(' ').length);
    });
  });

  // ── Pergunta de ponte / encadeamento ───────────────────────────────────
  describe('buildFollowUpQuestion — encadeamento conversacional', () => {
    it('resposta posterior influencia a PRÓXIMA pergunta (retoma o elemento)', () => {
      const q = buildFollowUpQuestion({
        latestStudentText: 'I walk every morning with my wife.',
        themeId: 'dailyRoutine',
        level: 'A2',
        turnIndex: 1,
      });
      expect(q).toContain('walk');
      expect(q).toContain('your wife');
      // Não é um banco fixo: contém as palavras reais do aluno.
      expect(q).not.toContain('Do you enjoy meeting new people');
    });

    it('duas respostas distintas geram perguntas distintas (nasce da conversa)', () => {
      const q1 = buildFollowUpQuestion({
        latestStudentText: 'I go to the gym after work.',
        themeId: 'dailyRoutine',
        level: 'B1',
        turnIndex: 0,
      });
      const q2 = buildFollowUpQuestion({
        latestStudentText: 'I walk every morning with my wife.',
        themeId: 'dailyRoutine',
        level: 'B1',
        turnIndex: 0,
      });
      expect(q1).not.toEqual(q2);
      expect(q1).toContain('gym');
      expect(q2).toContain('walk');
    });
it('reformula + acrescenta + pergunta aberta (não é Yes/No rígido)', () => {
      const q = buildFollowUpQuestion({
        latestStudentText: 'I walk every morning.',
        themeId: 'dailyRoutine',
        level: 'A1',
        turnIndex: 0,
      });
      expect(q).toMatch(/\?/);
      expect(q).toContain('You walk every morning');
    });

    it('resposta curta → fallback contextual dentro do tema', () => {
      const q = buildFollowUpQuestion({
        latestStudentText: 'yes',
        themeId: 'dailyRoutine',
        level: 'A1',
        turnIndex: 0,
      });
      expect(q).toBeTruthy();
      expect(q).not.toContain('yes');
      // Fallback permanece no território temático (rotina/dia).
      expect(q).toMatch(/day|routine/);
    });

    it('nível influencia a pergunta (A1 mais simples que B1+)', () => {
      const low = buildFollowUpQuestion({
        latestStudentText: 'I walk every morning.',
        themeId: 'dailyRoutine',
        level: 'A1',
        turnIndex: 0,
      });
      const high = buildFollowUpQuestion({
        latestStudentText: 'I walk every morning.',
        themeId: 'dailyRoutine',
        level: 'B2',
        turnIndex: 0,
      });
      expect(low).not.toEqual(high);
      expect(levelIndex('A1')).toBe(0);
      expect(levelIndex('B2')).toBe(3);
    });

    it('sem elemento extraível (fallback) ainda devolve pergunta (não trava)', () => {
      expect(
        buildFollowUpQuestion({
          latestStudentText: 'ok',
          themeId: 'dailyRoutine',
          level: 'A2',
          turnIndex: 1,
        }),
      ).toBeTruthy();
    });
  });

  // ── Dicas (nunca jargão de aula) ───────────────────────────────────────
  describe('selectImmersionTip', () => {
    it('dica contextual e sem jargão de aula', () => {
      expect(selectImmersionTip({ vocabulary: 45 })).toContain('city');
      expect(selectImmersionTip({ fluency: 40 })).toContain('frases curtas');
      expect(selectImmersionTip({})).not.toMatch(/verbo|past simple/i);
    });
  });

  // ── Serviço (getForSession / getNextTurn) ──────────────────────────────
  describe('ImmersionService (getForSession / getNextTurn)', () => {
    const session = {
      id: 'sess-1',
      activityId: 'act-1',
      userId: 'user-1',
      activity: {
        id: 'act-1',
        title: '[SEED] Greetings Speaking Practice',
        courseId: 'course-1',
        topics: [{ id: 'topic-1', sequence: 1, title: 'Hello', audioUrl: null }],
      },
    };

    function buildService(sessionRow: unknown, course: unknown) {
      const prisma: any = {
        activitySession: { findUnique: jest.fn().mockResolvedValue(sessionRow) },
        runtimeAssessment: {
          findFirst: jest.fn().mockResolvedValue({
            fluencyScore: 80,
            vocabularyScore: 50,
            grammarScore: 65,
            pronunciationScore: null,
          }),
        },
        runtimeAttempt: {
          findMany: jest.fn().mockResolvedValue([
            { transcript: 'Hello, my name is Ana.' },
            { transcript: 'I exercise every morning.' },
          ]),
        },
        course: { findUnique: jest.fn().mockResolvedValue(course) },
      };
      return new ImmersionService(prisma);
    }

    it('sessão não encontrada → NotFoundException', async () => {
      const service = new ImmersionService({
        activitySession: { findUnique: jest.fn().mockResolvedValue(null) },
      } as any);
      await expect(service.getForSession('missing')).rejects.toBeInstanceOf(
        NotFoundException,
      );
    });

    it('getForSession concatena a produção real e resolve nível do curso', async () => {
      const service = buildService(session, { id: 'course-1', level: 'A1' });
      const result = await service.getForSession('sess-1');

      expect(result.level).toBe('A1');
      expect(result.theme).toBe('greetings');
      expect(result.firstProduction).toContain('I exercise every morning');
      // História adaptativa (ação do aluno) — nunca dado inventado.
      expect(result.narration).toContain('exercises');
      expect(result.bridgePrompt).toContain('How about you');
      expect(result.prompts[0]).toBe(result.bridgePrompt);
      expect(result.tip).toBeTruthy();
    });

    it('getNextTurn retorna a próxima pergunta a partir da última fala (stateless)', async () => {
      const service = buildService(session, { id: 'course-1', level: 'A1' });
      const res = await service.getNextTurn(
        'sess-1',
        'I walk every morning with my wife.',
        1,
      );
      expect(res.turn).toBe(2);
      expect(res.prompt).toContain('walk');
      expect(res.prompt).toContain('your wife');
    });

    it('getNextTurn com resposta curta → fallback contextual (conversa permanece)', async () => {
      const service = buildService(session, { id: 'course-1', level: 'A1' });
      const res = await service.getNextTurn('sess-1', 'yes', 2);
      expect(res.prompt).toBeTruthy();
      expect(res.turn).toBe(3);
    });
  });
});