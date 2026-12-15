import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../core/database/prisma';
import { resolveInterestDomains } from '../utils/interest-normalizer';

/**
 * B2-20 — Recommendation Generator determinístico (MVP, sem ML/IA/embeddings).
 * Conecta o Assessment real (fl_runtime_assessment) à recomendação servida por
 * GET /recommendation/current (fl_recommendation).
 */

export type RecommendationType =
  | 'START'
  | 'REINFORCE'
  | 'CONTINUE'
  | 'ADVANCE';

export interface RecommendationDecision {
  type: RecommendationType;
  reason: string;
  priority: number;
}

export const RECOMMENDATION_THRESHOLD_REINFORCE = 70;
export const RECOMMENDATION_THRESHOLD_ADVANCE = 90;
const RECOMMENDATION_TTL_MS = 7 * 24 * 60 * 60 * 1000; // 7 dias

/** Rótulo canónico de exibição por contentDomain (título da atividade sob demanda). */
export const CONTENT_DOMAIN_LABELS: Record<string, string> = {
  sports: 'Sports',
  business: 'Business',
  technology: 'Technology',
  travel: 'Travel',
  culture: 'Culture',
  science: 'Science',
  health: 'Health',
  entertainment: 'Entertainment',
};

/** Label canónico (fallback para o próprio domain quando desconhecido). */
export function contentDomainLabel(domain: string): string {
  return CONTENT_DOMAIN_LABELS[domain] ?? domain;
}

export interface RecommendationAssessmentLike {
  overallScore?: number | null;
  fluencyScore?: number | null;
  pronunciationScore?: number | null;
  vocabularyScore?: number | null;
  grammarScore?: number | null;
}
/**
 * Decider puro — sem I/O. Recebe o assessment e devolve a decisão
 * determinística (tipo, motivo e prioridade).
 *
 *   score null -> START       (fallback: atividade inicial)
 *   score < 70 -> REINFORCE   (refazer atividade / skill mais fraca)
 *   70..89     -> CONTINUE    (próxima atividade da mesma trilha)
 *   score >=90 -> ADVANCE     (avançar para o próximo módulo)
 */
export function generateRecommendationDecision(
  input: RecommendationAssessmentLike,
): RecommendationDecision {
  const score = input.overallScore ?? null;

  if (score == null) {
    return {
      type: 'START',
      reason:
        'Você ainda não concluiu uma atividade avaliada. Comece pela atividade inicial da trilha.',
      priority: 1,
    };
  }

  if (score < RECOMMENDATION_THRESHOLD_REINFORCE) {
    return {
      type: 'REINFORCE',
      reason: `Seu desempenho foi ${Math.round(score)}%. Refaça a atividade para reforçar ${findWeakestSkill(input)}.`,
      priority: 3,
    };
  }

  if (score < RECOMMENDATION_THRESHOLD_ADVANCE) {
    return {
      type: 'CONTINUE',
      reason: `Bom desempenho (${Math.round(score)}%). Siga para a próxima atividade da trilha.`,
      priority: 2,
    };
  }

  return {
    type: 'ADVANCE',
    reason: `Excelente desempenho (${Math.round(score)}%). Avance para o próximo módulo.`,
    priority: 4,
  };
}

/** Fraqueza determinística: menor sub-score não-nulo do assessment. */
export function findWeakestSkill(
  assessment: RecommendationAssessmentLike | null,
): string {
  const entries: Array<[string, number | null | undefined]> = [
    ['Fluência', assessment?.fluencyScore],
    ['Pronúncia', assessment?.pronunciationScore],
    ['Vocabulário', assessment?.vocabularyScore],
    ['Gramática', assessment?.grammarScore],
  ];
  const present = entries.filter(
    (e): e is [string, number] => typeof e[1] === 'number',
  );
  if (present.length === 0) return 'a habilidade mais fraca';
  present.sort((a, b) => a[1] - b[1]);
  return present[0][0];
}
@Injectable()
export class RecommendationService {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * Gera e persiste a recomendação a partir do assessment real da sessão.
   * Idempotente: mantém UMA linha ativa por usuário (update quando existir).
   */
  async generate(userId: string, sessionId: string) {
    const assessment = await this.prisma.runtimeAssessment.findFirst({
      where: { sessionId },
      orderBy: { createdAt: 'desc' },
    });
    const session = await this.prisma.activitySession.findUnique({
      where: { id: sessionId },
    });

    const decision = generateRecommendationDecision(assessment ?? {});

    let activityId: string | null = null;
    switch (decision.type) {
      case 'REINFORCE':
        activityId = session?.activityId ?? null;
        break;
      case 'START':
        activityId = await this.firstActivityId(userId);
        break;
      case 'CONTINUE':
      case 'ADVANCE':
        activityId = await this.nextActivityId(userId, session?.activityId ?? null);
        break;
    }
    // Fallback cirúrgico: se a resolução falhar, repete a atividade da sessão.
    if (!activityId && session?.activityId) activityId = session.activityId;

    return this.persist(userId, {
      activityId,
      priority: decision.priority,
      reason: decision.reason,
    });
  }

  /** GET /recommendation/current — nunca 404 nem vazio. */
  async getCurrent(userId: string) {
    const profile = await this.prisma.profile.findUnique({ where: { userId } });

    let rec = await this.prisma.recommendation.findFirst({
      where: { userId, expiresAt: { gte: new Date() } },
      orderBy: { priority: 'desc' },
    });

    if (!rec) {
      rec = await this.generateFallback(userId);
    } else if (
      !(await this.isRecommendationCompatible(profile, rec)) ||
      (await this.isActivityCompleted(userId, rec.activityId))
    ) {
      // Recommendation ativa porém incompatível (interesses atuais do perfil)
      // OU que já aponta para uma Activity já concluída pelo usuário
      // (anti-repetição acidental): regenera reutilizando selectCandidate/persist.
      // A Activity antiga não é tocada e permanece no catálogo.
      rec = await this.generateFallback(userId);
    }

    const activity = rec.activityId
      ? await this.prisma.activity.findUnique({
          where: { id: rec.activityId },
        })
      : null;

    return {
      activityId: rec.activityId,
      title: activity?.title ?? 'Atividade recomendada',
      reason: rec.reason ?? 'Baseado no seu progresso',
      estimatedMinutes: activity?.estimatedMinutes ?? 10,
    };
  }

  /**
   * Revalidação read-time: a Recommendation só é considerada válida se a
   * Activity apontada continuar dentro dos domínios dos interesses ATUAIS do
   * perfil (fl_profile.interests), via `resolveInterestDomains`.
   * Legado (interests null/[] ) é preservado — sem revalidação.
   */
  private isRecommendationCompatible(
    profile: { interests?: unknown } | null,
    rec: { activityId: string | null },
  ): Promise<boolean> {
    const domains = resolveInterestDomains(profile?.interests);
    if (!domains || domains.length === 0) return Promise.resolve(true); // legado preservado

    const contentDomain = rec.activityId
      ? this.prisma.activity
          .findUnique({ where: { id: rec.activityId } })
          .then((a) => a?.contentDomain ?? null)
      : Promise.resolve(null);
    return contentDomain.then(
      (domain) => !!domain && domains.includes(domain),
    );
  }

  /** Anti-repetição acidental (read-time): uma Activity já concluída não deve
   *  ser oferecida pela Recommendation. REINFORCE intencional segue por
   *  POST /activity-session e não passa por este filtro (usa a activity da
   *  própria sessão). */
  private async isActivityCompleted(
    userId: string,
    activityId: string | null,
  ): Promise<boolean> {
    if (!activityId) return true;
    const completion = await this.prisma.activityCompletion.findFirst({
      where: { userId, activityId },
      select: { id: true },
    });
    return !!completion;
  }

  private async firstActivityId(
    userId: string,
  ): Promise<string | null> {
    const first = await this.selectCandidate(userId, null);
    return first?.id ?? null;
  }

  private async nextActivityId(
    userId: string,
    currentActivityId: string | null,
  ): Promise<string | null> {
    const next = await this.selectCandidate(userId, currentActivityId);
    return next?.id ?? null;
  }

  /**
   * Candidato respeitando os interesses ESCOLHIDOS do aluno (regra definitiva).
   *
   * - Somente `fl_profile.interests` participa; a ORDEM de armazenamento é
   *   preservada (primeiro interesse com atividade elegível vence).
   * - Nenhum domínio escolhido com conteúdo -> cria conteúdo SOB DEMANDA apenas
   *   para o PRIMEIRO interesse (nunca para domínio não escolhido).
   * - Perfil sem interesses (legado/usuário antigo) -> genérica `contentDomain
   *   null` preservada (comportamento anterior).
   */
  private async selectCandidate(
    userId: string,
    currentActivityId: string | null,
  ) {
    const profile = await this.prisma.profile.findUnique({ where: { userId } });
    const domains = resolveInterestDomains(profile?.interests);
    const current = currentActivityId ? { id: { not: currentActivityId } } : {};
    const eligible = eligibleRecommendationActivityWhere();

    if (domains && domains.length > 0) {
      // 1) Resolve na ORDEM armazenada: primeiro domínio com atividade vence.
      for (const domain of domains) {
        const byDomain = await this.prisma.activity.findFirst({
          where: {
            ...eligible,
            ...current,
            contentDomain: domain,
            completions: { none: { userId } },
          },
          orderBy: { createdAt: 'asc' },
        });
        if (byDomain) return byDomain;
      }

      // 2) Nenhum dos escolhidos tem conteúdo: cria APENAS para o primeiro.
      return this.ensureDomainActivity(userId, domains[0], currentActivityId ?? null);
    }

    // 3) Legado: sem interesses -> genérica explícita `contentDomain = null`.
    return this.prisma.activity.findFirst({
      where: {
        ...eligible,
        ...current,
        contentDomain: null,
        completions: { none: { userId } },
      },
      orderBy: { createdAt: 'asc' },
    });
  }

  /**
   * Criação de conteúdo sob demanda (regra definitiva).
   *
   * Reutiliza atividade elegível existente do mesmo domínio (idempotente);
   * nunca cria conteúdo para domínio não escolhido. A atividade criada usa
   * título SEM o prefixo `[SEED]` (elegível à recomendação) e acompanha 3
   * tópicos iniciais de prática falada para o fluxo runtime T3.
   */
  private async ensureDomainActivity(
    userId: string,
    domain: string,
    currentActivityId: string | null,
  ) {
    const eligible = {
      ...eligibleRecommendationActivityWhere(),
      contentDomain: domain,
      completions: { none: { userId } },
    };
    const already = await this.prisma.activity.findFirst({
      where: currentActivityId
        ? { ...eligible, id: { not: currentActivityId } }
        : eligible,
      orderBy: { createdAt: 'asc' },
    });
    if (already) return already;

    const label = contentDomainLabel(domain);
    return this.prisma.activity.create({
      data: {
        title: `Let us Talk ${label} — Conversation Practice`,
        description: `Practice spontaneous conversation about ${label.toLowerCase()}.`,
        contentDomain: domain,
        category: 'speaking',
        difficulty: 'easy',
        estimatedMinutes: 10,
        isActive: true,
        topics: {
          create: [
            {
              sequence: 1,
              title: 'Introducing the Theme',
              prompt: `Say: I would like to talk a bit about ${label}.`,
              expectedAnswer: `I would like to talk about ${label}.`,
              estimatedSeconds: 20,
            },
            {
              sequence: 2,
              title: 'Sharing Your Experience',
              prompt: `Say: tell me about ${label} in your routine.`,
              expectedAnswer: `For me, ${label} is part of my routine.`,
              estimatedSeconds: 20,
            },
            {
              sequence: 3,
              title: 'Asking Questions',
              prompt: 'Say: and what do you think about this topic?',
              expectedAnswer: 'And what do you think about this topic?',
              estimatedSeconds: 20,
            },
          ],
        },
      },
    });
  }

  /** Fallback determinístico para usuário novo / sem histórico. */
  private async generateFallback(userId: string) {
    const activityId = await this.firstActivityId(userId);
    const decision = generateRecommendationDecision({});
    return this.persist(userId, {
      activityId,
      priority: decision.priority,
      reason: decision.reason,
    });
  }

  private async persist(
    userId: string,
    data: { activityId: string | null; priority: number; reason: string },
  ) {
    const expiresAt = new Date(Date.now() + RECOMMENDATION_TTL_MS);
    const existing = await this.prisma.recommendation.findFirst({
      where: { userId, expiresAt: { gte: new Date() } },
      orderBy: { generatedAt: 'desc' },
    });

    if (existing) {
      return this.prisma.recommendation.update({
        where: { id: existing.id },
        data: {
          activityId: data.activityId,
          priority: data.priority,
          reason: data.reason,
          generatedAt: new Date(),
          expiresAt,
        },
      });
    }

    return this.prisma.recommendation.create({
      data: {
        userId,
        activityId: data.activityId,
        priority: data.priority,
        reason: data.reason,
        expiresAt,
      },
    });
  }
}

export function eligibleRecommendationActivityWhere() {
  return {
    isActive: true,
    title: {
      not: {
        startsWith: '[SEED]',
      },
    },
  } as const;
}