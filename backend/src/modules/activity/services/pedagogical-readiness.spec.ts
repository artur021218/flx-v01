import {
  isReadyForNextLevel,
  PEDAGOGICAL_READINESS_THRESHOLD,
  RELEVANT_COMPETENCY_IDS,
} from './pedagogical-readiness';

describe('isReadyForNextLevel — fundação da prontidão pedagógica (CLINE B)', () => {
  it('60/60/60/60 → NOT READY (false)', () => {
    expect(
      isReadyForNextLevel({
        Speaking: 60,
        Vocabulary: 60,
        Grammar: 60,
        Pronunciation: 60,
      }),
    ).toBe(false);
  });

  it('89/89/89/89 → NOT READY (false)', () => {
    expect(
      isReadyForNextLevel({
        Speaking: 89,
        Vocabulary: 89,
        Grammar: 89,
        Pronunciation: 89,
      }),
    ).toBe(false);
  });

  it('90/90/90/90 → READY (true)', () => {
    expect(
      isReadyForNextLevel({
        Speaking: 90,
        Vocabulary: 90,
        Grammar: 90,
        Pronunciation: 90,
      }),
    ).toBe(true);
  });

  it('90/90/89/90 → NOT READY (uma competência abaixo do threshold)', () => {
    expect(
      isReadyForNextLevel({
        Speaking: 90,
        Vocabulary: 90,
        Grammar: 89,
        Pronunciation: 90,
      }),
    ).toBe(false);
  });

  it('100/100/100/89 → NOT READY (a menor competência impede)', () => {
    expect(
      isReadyForNextLevel({
        Speaking: 100,
        Vocabulary: 100,
        Grammar: 100,
        Pronunciation: 89,
      }),
    ).toBe(false);
  });

  it('conjunto vazio → NOT READY (sem evidência não avança)', () => {
    expect(isReadyForNextLevel({})).toBe(false);
  });

  it('competência ausente (Pronunciation não medida) → NOT READY', () => {
    expect(
      isReadyForNextLevel({
        Speaking: 100,
        Vocabulary: 100,
        Grammar: 100,
      }),
    ).toBe(false);
  });

  it('competência com valor null ou undefined → NOT READY', () => {
    expect(
      isReadyForNextLevel({
        Speaking: 100,
        Vocabulary: 100,
        Grammar: 100,
        Pronunciation: null,
      }),
    ).toBe(false);
    expect(
      isReadyForNextLevel({
        Speaking: 100,
        Vocabulary: undefined,
        Grammar: 100,
        Pronunciation: 100,
      }),
    ).toBe(false);
  });

  it('valores limite: 89 → false, 89.5 → false, 90 → true, 90.0 → true', () => {
    const ready = {
      Speaking: 90,
      Vocabulary: 90,
      Grammar: 90,
      Pronunciation: 90,
    };
    expect(isReadyForNextLevel({ ...ready, Grammar: 89 })).toBe(false);
    expect(isReadyForNextLevel({ ...ready, Grammar: 89.5 })).toBe(false);
    expect(isReadyForNextLevel(ready)).toBe(true);
    expect(isReadyForNextLevel({ ...ready, Grammar: 90.0 })).toBe(true);
  });

  it('competências independentes: só as relevantes participam do gate', () => {
    // Pronunciation ruim/irrelevante NÃO bloqueia quando fora do gate.
    expect(
      isReadyForNextLevel(
        {
          Speaking: 90,
          Vocabulary: 90,
          Grammar: 90,
          Pronunciation: 5, // fora do conjunto relevante para este gate
        },
        { relevantCompetencies: ['Speaking', 'Vocabulary', 'Grammar'] },
      ),
    ).toBe(true);

    // A mesma competência, dentro do conjunto relevante e abaixo, bloqueia.
    expect(
      isReadyForNextLevel(
        {
          Speaking: 90,
          Vocabulary: 89,
          Grammar: 90,
        },
        { relevantCompetencies: ['Speaking', 'Vocabulary', 'Grammar'] },
      ),
    ).toBe(false);
  });

  it('conjunto de competências relevantes vazio → NOT READY (gate vazio)', () => {
    expect(isReadyForNextLevel({}, { relevantCompetencies: [] })).toBe(false);
  });

  it('threshold customizado é respeitado (opção da fundação)', () => {
    const at70 = {
      Speaking: 70,
      Vocabulary: 70,
      Grammar: 70,
      Pronunciation: 70,
    };
    expect(isReadyForNextLevel(at70, { threshold: 70 })).toBe(true);
    // Default provisório (90) permanece o padrão quando não informado.
    expect(isReadyForNextLevel(at70)).toBe(false);
    expect(isReadyForNextLevel({ ...at70, Vocabulary: 69 }, { threshold: 70 })).toBe(false);
  });

  it('constantes exportadas são coerentes com a regra', () => {
    expect(PEDAGOGICAL_READINESS_THRESHOLD).toBe(90);
    expect(RELEVANT_COMPETENCY_IDS).toEqual([
      'Speaking',
      'Vocabulary',
      'Grammar',
      'Pronunciation',
    ]);
  });
});