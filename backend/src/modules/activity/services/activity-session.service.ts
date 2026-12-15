import {
  Injectable,
  NotFoundException,
  BadRequestException,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
import { ActivitySessionRepository } from '../repositories/activity-session.repository';
import { ActivityRepository } from '../repositories/activity.repository';
import { PrismaService } from '../../../core/database/prisma';
import { resolveInterestDomains } from '../utils/interest-normalizer';
import { ProgressionService } from '../../learning/services/progression.service';
import { generateRecommendationDecision } from './recommendation.service';

@Injectable()
export class ActivitySessionService {
  constructor(
    private readonly sessionRepo: ActivitySessionRepository,
    private readonly activityRepo: ActivityRepository,
    private readonly prisma: PrismaService,
    private readonly progressionService: ProgressionService,
  ) {}

  async create(userId: string, activityId: string) {
    const activity = await this.activityRepo.findById(activityId);
    if (!activity) throw new NotFoundException('Activity not found');
    if (!activity.isActive) throw new BadRequestException('Activity is not active');

    const session = await this.sessionRepo.create({ userId, activityId });

    return {
      sessionId: session.id,
      activityId: session.activityId,
      status: 'READY',
    };
  }

  /**
   * POST /activity-session/for-lesson — cria uma sessão para a PRÓXIMA
   * Activity required disponível da Lesson (isRequired=true, ativa, não
   * concluída, ordenada por `order`).
   *
   * NUNCA retorna Activity de outra Lesson e NUNCA usa fallback/catálogo.
   *  - Lesson sem Activity required ativa  → 409 LESSON_CONTENT_PENDING
   *  - Lesson concluída + curso concluído  → 409 COURSE_COMPLETED
   */
  async createForLesson(userId: string, lessonId: string) {
    const lesson = await this.prisma.lesson.findUnique({
      where: { id: lessonId },
      include: { unit: { select: { courseId: true } } },
    });
    if (!lesson) throw new NotFoundException('Lesson not found');

    const activity = await this.progressionService.getNextAvailableActivity(userId, lessonId);
    if (activity) {
      const session = await this.sessionRepo.create({ userId, activityId: activity.id });
      return {
        sessionId: session.id,
        activityId: activity.id,
        lessonId,
        activityTitle: activity.title,
      };
    }

    const hasContent = await this.progressionService.lessonHasContent(lessonId);
    if (!hasContent) {
      throw new HttpException(
        {
          code: 'LESSON_CONTENT_PENDING',
          lessonId,
          message: 'Lesson has no available activity.',
        },
        HttpStatus.CONFLICT,
      );
    }

    // Sem activity disponível porque a Lesson já está concluída.
    const courseCompleted = await this.progressionService.isCourseCompleted(
      userId,
      lesson.unit.courseId,
    );
    if (courseCompleted) {
      throw new HttpException({ code: 'COURSE_COMPLETED' }, HttpStatus.CONFLICT);
    }

    throw new HttpException(
      {
        code: 'LESSON_CONTENT_PENDING',
        lessonId,
        message: 'Lesson has no available activity.',
      },
      HttpStatus.CONFLICT,
    );
  }

  async getSession(sessionId: string) {
    const session = await this.sessionRepo.findById(sessionId);
    if (!session) throw new NotFoundException('Session not found');
    return session;
  }

  /**
   * REINFORCE V1 — orquestrador de continuidade adaptativa (Backend).
   *
   * Gatilho real (B16-D): `overallScore < 70` da sessão concluída.
   * Ação: repetição intencional da MESMA Activity que gerou o resultado —
   * cria uma NOVA ActivitySession para a nova tentativa.
   *
   * Ciclo de vida de dados:
   *   - NUNCA cria/sobrescreve/deleta/Invalida a ActivityCompletion anterior;
   *   - cria apenas uma nova ActivitySession (a infra existente de sessão já
   *     aceita re-executar o mesmo activityId — sem unicidade userId+activityId).
   *
   * Sinais preservados (sem efeitos colaterais):
   *   - CONTINUE (70 <= score < 90)  → retorna decisão, NÃO gera sessão; o
   *     Gold Path (Summary → Próxima atividade → for-lesson → Runtime)
   *     permanece intacto e é o caminho em curso.
   *   - ADVANCE (score >= 90)        → retorna decisão, NÃO gera sessão, sem
   *     alterar difficultyLevel/XP (engines futuras).
   *   - START (score == null)        → retorna decisão, sem gerar sessão
   *     (definição de UI de start segue PENDING em produto).
   *
   * REINFORCE é reuso intencional e NÃO passa pelo filtro de anti-repetição
   * da Recommendation (que continua ignorando Activities já concluídas).
   */
  async resolveContinuation(userId: string, sourceSessionId: string) {
    const source = await this.prisma.activitySession.findUnique({
      where: { id: sourceSessionId },
      select: { id: true, userId: true, activityId: true },
    });
    if (!source || source.userId !== userId) {
      throw new NotFoundException('Session not found');
    }

    const assessment = await this.prisma.runtimeAssessment.findFirst({
      where: { sessionId: sourceSessionId },
      orderBy: { createdAt: 'desc' },
      select: { overallScore: true },
    });

    const decision = generateRecommendationDecision(assessment ?? {});

    switch (decision.type) {
      case 'REINFORCE': {
        // overallScore != null && < 70 — repetição intencional da mesma Activity.
        const retryActivityId = source.activityId;
        const retry = await this.sessionRepo.create({
          userId,
          activityId: retryActivityId,
        });
        return {
          state: 'REINFORCE' as const,
          activityId: retryActivityId,
          retryActivityId,
          sessionId: retry.id,
        };
      }
      case 'START':
        return { state: 'START' as const };
      case 'CONTINUE':
        return { state: 'CONTINUE' as const };
      case 'ADVANCE':
        return { state: 'ADVANCE' as const };
    }
  }

  /**
   * Resume discovery (READ-ONLY).
   *
   * Retorna a execução retomável mais recente do usuário autenticado (RuntimeState
   * ACTIVE ou IN_PROGRESS), derivada exclusivamente do JWT (userId). Se não
   * existir execução retomável, responde 200 com hasActiveSession:false —
   * nunca lança erro.
   *
   * Uma execução encontrada só é oferecida para retomada se continuar
   * compatível com os interesses ATUAIS do perfil (Activity.content_domain
   * entre os domínios resolvidos de fl_profile.interests). Quando incompatível,
   * retorna hasActiveSession:false SEM apagar/alterar nenhum registro.
   */
  async getResume(userId: string) {
    const state = await this.sessionRepo.findLatestActiveResume(userId);

    if (!state) {
      return { hasActiveSession: false };
    }

    if (!(await this.isResumeCompatible(userId, state))) {
      return { hasActiveSession: false };
    }

    return {
      hasActiveSession: true,
      activitySessionId: state.sessionId,
      activityId: state.session.activityId,
      currentTopic: state.currentTopic,
      runtimeStatus: state.status,
      updatedAt: state.updatedAt.toISOString(),
    };
  }

  /**
   * Compatibilidade com os interesses ATUAIS do perfil. Reutiliza
   * `resolveInterestDomains`, a MESMA semântica do RecommendationService
   * (isRecommendationCompatible): única conversão Tecnologia→technology,
   * Viagens→travel, Ciência→science.
   *
   * Legado preservado: interests null/[]/não-array → sempre compatível.
   * Com interesses definidos, a Activity precisa ter content_domain não-nulo
   * e presente nos domínios resolvidos (content_domain null → incompatível,
   * idêntico ao comportamento do Recommendation).
   */
  private async isResumeCompatible(
    userId: string,
    state: {
      session: { activity?: { contentDomain?: string | null } | null };
    },
  ): Promise<boolean> {
    const profile = await this.prisma.profile.findUnique({ where: { userId } });
    const domains = resolveInterestDomains(profile?.interests);
    if (!domains || domains.length === 0) return true; // legado preservado

    const contentDomain = state.session.activity?.contentDomain ?? null;
    return !!contentDomain && domains.includes(contentDomain);
  }
}