import {
  generateRecommendationDecision,
  findWeakestSkill,
} from '../src/modules/activity/services/recommendation.service';

/**
 * B2-20 — Recommendation Generator determinístico (Assessment -> fl_recommendation).
 * Caso 1: score baixo (< 70) -> REINFORCE
 * Caso 2: score médio (70-89) -> CONTINUE
 * Caso 3: score alto (>= 90) -> ADVANCE
 * Caso 4: sem histórico -> START (fallback determinístico)
 *
 * Run: npx jest --config test/jest-e2e.json recommendation_generator
 *      (ou npx jest test/recommendation_generator.spec.ts --rootDir .)
 */

describe('RecommendationGenerator B2-20 (test/ contract)', () => {
  it('Caso 1: score baixo -> REINFORCE', () => {
    const d = generateRecommendationDecision({
      overallScore: 55,
      pronunciationScore: 40,
      fluencyScore: 70,
    });
    expect(d.type).toBe('REINFORCE');
    expect(d.reason).toContain('Pronúncia');
    expect(d.priority).toBe(3);
  });

  it('Caso 2: score médio -> CONTINUE', () => {
    const d = generateRecommendationDecision({ overallScore: 78 });
    expect(d.type).toBe('CONTINUE');
    expect(d.priority).toBe(2);
  });

  it('Caso 3: score alto -> ADVANCE', () => {
    const d = generateRecommendationDecision({ overallScore: 94 });
    expect(d.type).toBe('ADVANCE');
    expect(d.priority).toBe(4);
  });

  it('Caso 4: fallback determinístico (sem histórico)', () => {
    const d = generateRecommendationDecision({});
    expect(d.type).toBe('START');
    expect(d.reason).toContain('atividade inicial');
    expect(d.priority).toBe(1);

    // Idempotência do decider: mesma entrada -> mesma decisão.
    expect(generateRecommendationDecision({})).toEqual(d);
  });

  it('threshold boundary: 70 exato = CONTINUE; 90 exato = ADVANCE', () => {
    expect(generateRecommendationDecision({ overallScore: 70 }).type).toBe(
      'CONTINUE',
    );
    expect(generateRecommendationDecision({ overallScore: 90 }).type).toBe(
      'ADVANCE',
    );
  });

  it('findWeakestSkill: menor score não-nulo', () => {
    expect(
      findWeakestSkill({
        fluencyScore: 90,
        vocabularyScore: null,
        grammarScore: 50,
        pronunciationScore: 60,
      }),
    ).toBe('Gramática');
  });
});