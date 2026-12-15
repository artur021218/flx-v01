import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { ContentService } from '../../content/services';
import { LessonContentAssembler } from '../../content/assemblers';
import { RuntimeRepository } from '../repositories/runtime.repository';
import { ProgressionService } from '../../learning/services/progression.service';
import { runtimeNextPrompt, runtimeOpeningPrompt } from '../utils/runtime-conversation';
import { resolveImmersionTheme } from '../../activity/services/immersion.service';
import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class RuntimeService {
  constructor(
    private readonly contentService: ContentService,
    private readonly lessonContentAssembler: LessonContentAssembler,
    private readonly runtimeRepo: RuntimeRepository,
    private readonly progressionService: ProgressionService,
    private readonly prisma: PrismaService,
  ) {}

  /** Resolve nível do curso e território da Activity (para o adaptador). */
  private async activityContext(session: { activityId: string | null }) {
    if (!session.activityId) {
      return { level: 'A1' as const, themeId: 'dailyRoutine' as const };
    }
    const activity = await this.prisma.activity.findUnique({
      where: { id: session.activityId },
    });
    let level = 'A1';
    if (activity?.courseId) {
      const course = await this.prisma.course.findUnique({
        where: { id: activity.courseId },
      });
      level = course?.level ?? 'A1';
    }
    const themeId = resolveImmersionTheme(activity?.title ?? null);
    return { level, themeId };
  }

  /**
   * Gera o `nextPrompt` (Runtime Conversacional Adaptativo V1) a partir do
   * transcript do turno anterior. Reutiliza a capacidade da Immersion V1.2.
   */
  async buildNextPrompt(args: {
    session: { id: string; activityId: string | null };
    previousTranscript: string;
    topicPrompt: string;
    attemptCount: number;
    variantSeed: string;
  }) {
    const ctx = await this.activityContext(args.session);
    const prompt = runtimeNextPrompt({
      latestStudentText: args.previousTranscript,
      themeId: ctx.themeId,
      level: ctx.level,
      variantSeed: args.variantSeed,
      turnIndex: args.attemptCount,
    });
    return prompt;
  }

  async getLessonRuntime(lessonId: string) {
  try {
    const lessonContent =
      await this.contentService.findLessonContent(lessonId);

    console.log('LessonContent:', lessonContent);

    if (!lessonContent) {
      throw new NotFoundException('Lesson not found');
    }

    return this.lessonContentAssembler.assemble(lessonContent);
  } catch (e) {
    console.error('Runtime Error:', e);
    throw e;
  }
}

  async getSessionRuntime(sessionId: string) {
    const session = await this.runtimeRepo.getSessionWithTopics(sessionId);
    if (!session) throw new NotFoundException('Session not found');

    const state = await this.runtimeRepo.getOrCreateState(sessionId);

    // Heartbeat: recuperar a sessão (resume/avanço) indica atividade real do
    // aluno. Só tocamos para sessões ainda não concluídas — assim polling
    // passivo pós-completação não vira atividade artificial.
    const isCompleted =
      session.status === 'COMPLETED' || state.status === 'COMPLETED';
    if (!isCompleted) {
      await this.runtimeRepo.touchLastActive(sessionId);
    }

    // Runtime Conversacional Adaptativo V1: próxima pergunta a partir da fala
    // anterior. O primeiro turno preserva o `ActivityTopic.prompt` (autoridade);
    // turnos seguintes consideram o transcript mais recente.
    const topic = (session as any).activity?.topics?.[state.currentTopic - 1];
    const topicPrompt = topic?.prompt ?? null;
    const attemptsList = session.attempts ?? [];
    const latest = attemptsList.sort(
      (a: any, b: any) => b.createdAt.getTime() - a.createdAt.getTime(),
    )[0];
    const previousTranscript = latest?.transcript ?? '';
    const ctx = await this.activityContext(session as any);

    let nextPrompt: string | null = null;
    if (previousTranscript.trim().length > 0 && topicPrompt) {
      nextPrompt = runtimeOpeningPrompt(
        topicPrompt,
        ctx.themeId,
        `${sessionId}:${session.activityId}`,
      );
      const followUp = await this.buildNextPrompt({
        session: session as any,
        previousTranscript,
        topicPrompt,
        attemptCount: attemptsList.length,
        variantSeed: `${sessionId}:${session.activityId}`,
      });
      if (followUp && followUp.trim().length > 0) {
        nextPrompt = followUp;
      }
    } else if (topicPrompt) {
      nextPrompt = runtimeOpeningPrompt(
        topicPrompt,
        ctx.themeId,
        `${sessionId}:${session.activityId}`,
      );
    }

    return {
      sessionId: session.id,
      activityId: session.activityId,
      status: isCompleted ? 'COMPLETED' : 'IN_PROGRESS',
      currentTopic: state.currentTopic,
      topics: (session as any).activity?.topics ?? [],
      totalTopics: (session as any).activity?.topics?.length ?? 0,
      nextPrompt,
      attempts: (session.attempts ?? []).map((attempt) => ({
        attemptId: attempt.id,
        topicId: attempt.topicId,
        transcript: attempt.transcript,
        durationMs: attempt.durationMs,
        startedAt: attempt.startedAt ?? null,
        createdAt: attempt.createdAt,
      })),
    };
  }

  async saveAttempt(data: {
    sessionId: string;
    topicId: string;
    transcript: string;
    durationMs: number;
    confidence?: number;
    startedAt?: Date | string;
  }) {
    const session = await this.runtimeRepo.getSessionWithTopics(data.sessionId);
    if (!session) throw new NotFoundException('Session not found');
    if (session.status === 'COMPLETED') throw new BadRequestException('Session already completed');

    const startedAtDate = data.startedAt
      ? new Date(data.startedAt)
      : new Date(Date.now() - Math.max(data.durationMs, 0));

    const attempt = await this.runtimeRepo.saveAttempt({
      ...data,
      confidence: data.confidence,
      // Fallback documentado: createdAt - durationMs quando o Mobile ainda
      // não envia startedAt. Nunca substitui durationMs e não altera
      // registros históricos (aqui só afeta o novo attempt).
      startedAt: startedAtDate,
    });

    // Heartbeat de atividade — sinal real de interação do aluno.
    await this.runtimeRepo.touchLastActive(data.sessionId);

    // Backend owns runtime progression (topics) e conclusão. A progressão
    // pedagógica é disparada APÓS a atividade terminar — registros idempotentes
    // (ActivityCompletion.completedAt + LessonProgress) tornam a sequência
    // convergente mesmo se um passo intermediário falhar.
    const state = await this.runtimeRepo.getOrCreateState(data.sessionId);
    const completedTopics = state.completedTopics + 1;
    const nextTopic = state.currentTopic + 1;
    const totalTopics = (session as any).activity?.topics?.length ?? 0;
    const status = nextTopic > totalTopics ? 'COMPLETED' : 'IN_PROGRESS';

    await this.runtimeRepo.updateState(data.sessionId, {
      currentTopic: nextTopic,
      completedTopics,
      status,
    });

    if (status === 'COMPLETED') {
      await this.runtimeRepo.finishSession(data.sessionId);
      await this.runtimeRepo.touchLastActive(data.sessionId);
      // Runtime NÃO conhece regras de Lesson/Unit/Course — o domínio
      // (ProgressionService) registra a conclusão e avança a jornada.
      await this.progressionService.completeActivity({
        userId: session.userId,
        activityId: session.activityId,
        sessionId: session.id,
      });
    }

    return {
      attemptId: attempt.id,
      accepted: true,
      sessionId: session.id,
      activityId: session.activityId,
      status,
      nextTopic: status === 'COMPLETED' ? null : nextTopic,
    };
  }

  async finishSession(sessionId: string) {
    const session = await this.runtimeRepo.getSessionWithTopics(sessionId);
    if (!session) throw new NotFoundException('Session not found');

    await this.runtimeRepo.updateState(sessionId, { status: 'COMPLETED' });
    await this.runtimeRepo.finishSession(sessionId);
    await this.runtimeRepo.touchLastActive(sessionId);
    await this.progressionService.completeActivity({
      userId: session.userId,
      activityId: session.activityId,
      sessionId: session.id,
    });

    return { sessionId, status: 'COMPLETED' };
  }
}