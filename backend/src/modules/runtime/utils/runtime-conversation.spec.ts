import {
  runtimeNextPrompt,
  runtimeOpeningPrompt,
} from './runtime-conversation';

describe('Runtime Conversacional Adaptativo V1 — funções puras', () => {
  const health = {
    themeId: 'health',
    level: 'A2' as const,
    variantSeed: 'ses:act',
    turnIndex: 0,
  };

  describe('runtimeOpeningPrompt (variação da pergunta inicial)', () => {
    it('primeiro turno preserva o objetivo original quando o tema é desconhecido', () => {
      const prompt = runtimeOpeningPrompt(
        'Say: Tell me about your health routine.',
        'unknown-theme',
        'ses:act',
      );
      expect(prompt).toContain('health routine');
    });

    it('mesma Activity com seeds diferentes → formulações iniciais podem variar', () => {
      const base = 'Say: Tell me about your health routine.';
      const a = runtimeOpeningPrompt(base, 'health', 'seed-A');
      const b = runtimeOpeningPrompt(base, 'health', 'seed-B');
      expect(a).toBeTruthy();
      expect(b).toBeTruthy();
    });

    it('mesmo seed → resultado determinístico', () => {
      const base = 'Say: Tell me about your health routine.';
      const a = runtimeOpeningPrompt(base, 'health', 'same-seed');
      const b = runtimeOpeningPrompt(base, 'health', 'same-seed');
      expect(a).toBe(b);
    });
  });

  describe('runtimeNextPrompt (follow-up baseado na fala)', () => {
    it('resposta "I walk every morning." → follow-up relacionado à fala', () => {
      const prompt = runtimeNextPrompt({
        latestStudentText: 'I walk every morning.',
        ...health,
      });
      expect(prompt).toContain('walk');
      expect(prompt).toMatch(/\?/);
    });

    it('resposta "I go to the gym after work." → follow-up usa gym/work dentro de Health', () => {
      const prompt = runtimeNextPrompt({
        latestStudentText: 'I go to the gym after work.',
        ...health,
      });
      expect(prompt).toContain('gym');
      expect(prompt).toContain('work');
    });

    it('resposta curta "yes" → fallback contextual (não inventa contexto)', () => {
      const prompt = runtimeNextPrompt({
        latestStudentText: 'yes',
        ...health,
      });
      expect(prompt).toBeTruthy();
      expect(prompt).not.toContain('yes');
      // Fallback permanece no território da Activity.
      expect(prompt).toMatch(/health|day|routine|walk/i);
    });

    it('resposta fora do tema "I like chess." → não abandona o território Health', () => {
      const prompt = runtimeNextPrompt({
        latestStudentText: 'I like chess.',
        ...health,
      });
      // Não vira conversa sobre chess.
      expect(prompt).not.toContain('chess');
      // Fallback contextual de Health.
      expect(prompt).toMatch(/health|day|routine|walk/i);
    });

    it('nível A1 → pergunta curta e simples', () => {
      const prompt = runtimeNextPrompt({
        latestStudentText: 'I walk every morning.',
        themeId: 'health',
        level: 'A1',
        variantSeed: 's1',
        turnIndex: 0,
      });
      expect(prompt.split(' ').length).toBeLessThan(20);
    });

    it('nível B2 → pergunta pode ser mais elaborada', () => {
      const prompt = runtimeNextPrompt({
        latestStudentText: 'I walk every morning.',
        themeId: 'health',
        level: 'B2',
        variantSeed: 's2',
        turnIndex: 0,
      });
      expect(prompt.split(' ').length).toBeGreaterThanOrEqual(10);
    });

    it('duas respostas diferentes → follow-ups diferentes quando há contexto', () => {
      const a = runtimeNextPrompt({
        latestStudentText: 'I walk every morning with my wife.',
        ...health,
      });
      const b = runtimeNextPrompt({
        latestStudentText: 'I go to the gym after work.',
        ...health,
      });
      expect(a).not.toBe(b);
    });
  });
});