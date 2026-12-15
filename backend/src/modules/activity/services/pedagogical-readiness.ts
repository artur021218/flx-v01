/**
 * FlyLang — Fundação da decisão de PRONTIDÃO PEDAGÓGICA (CLINE B).
 *
 * Conceitos distintos — NUNCA misturar:
 *   - sessão      → resultado momentâneo (RuntimeAssessment.overallScore);
 *   - competência → evolução consolidada (CompetencyProgress.currentScore);
 *   - readiness   → prontidão pedagógica (este módulo).
 *
 * A decisão usa SOMENTE os índices gerais consolidados das competências
 * (`CompetencyProgress.currentScore`). Nunca o score isolado da última sessão,
 * nunca XP.
 *
 * REGRA (primeira versão da fundação):
 *   todas as competências relevantes >= threshold → READY (true)
 *   qualquer competência relevante abaixo do threshold (ou ausente) → NOT READY
 *
 * THRESHOLD PROVISÓRIO: a investigação anterior confirmou que NÃO existe regra
 * oficial de prontidão pedagógica no projeto (não há readiness/proficiency
 * threshold por competência; os únicos thresholds são os de sessão do B16-F:
 * REINFORCE < 70 / ADVANCE >= 90, e `LessonAssessment.passingScore=70`, que não
 * participa do fluxo de atividades). O valor 90 abaixo é PROVISÓRIO — foi
 * adotado apenas para viabilizar a função e os testes (casos obrigatórios
 * fixam 90 como limite) e precisa ser fechado por Produto/Engenharia antes de
 * conectar a transição real de nível.
 */

export type CompetencyScore = number | null | undefined;
export type CompetencyScoreMap = Record<string, CompetencyScore>;

/** Competências que o assessment produz e persiste no CompetencyProgress. */
export const RELEVANT_COMPETENCY_IDS = [
  'Speaking',
  'Vocabulary',
  'Grammar',
  'Pronunciation',
] as const;

/**
 * PROVISÓRIO — ver nota do módulo. Valor 90 coerente com os casos de teste
 * obrigatórios (89 → NOT READY, 90 → READY). Fechar antes de usar na
 * transição real de nível.
 */
export const PEDAGOGICAL_READINESS_THRESHOLD = 90;

export interface ReadinessOptions {
  /** Sobrescreve o threshold provisório (uso restrito a gates específicos). */
  threshold?: number;
  /** Subconjunto de competências que participam do gate (default: canônicas). */
  relevantCompetencies?: readonly string[];
}

/**
 * Decide se o aluno está pronto para a próxima etapa pedagógica com base nos
 * índices gerais consolidados das competências.
 *
 * @param competencies  Map competênciaId → currentScore (índice consolidado).
 * @param options       threshold/competências relevantes opcionais.
 * @returns `true` apenas quando TODAS as competências relevantes possuem
 * currentScore >= threshold. Qualquer ausência/abaixo → `false`.
 */
export function isReadyForNextLevel(
  competencies: CompetencyScoreMap,
  options?: ReadinessOptions,
): boolean {
  const threshold = options?.threshold ?? PEDAGOGICAL_READINESS_THRESHOLD;
  const relevant = options?.relevantCompetencies ?? RELEVANT_COMPETENCY_IDS;

  // Empty-gate → sem critério definido, nunca declara prontidão.
  if (relevant.length === 0) return false;

  return relevant.every((competencyId) => {
    const score = competencies[competencyId];
    return typeof score === 'number' && score >= threshold;
  });
}