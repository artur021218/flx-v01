import {
  HttpException,
  HttpStatus,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { LessonStatus, Prisma } from '@prisma/client';
import { PrismaService } from '../../../core/database/prisma';

/**
 * ProgressionService — domínio da progressão pedagógica.
 *
 * DONO da conclusão de Lessons/Unidades/Course:
 *   1. registra ActivityCompletion (idempotente);
 *   2. decide se a Lesson foi concluída (todas as Activities required);
 *   3. marca LessonProgress COMPLETED;
 *   4. atualiza completedLessons;
 *   5. avança a posição (próxima Lesson / Unidade);
 *   6. detecta COURSE_COMPLETED;
 *   7. trata CONTENT_PENDING.
 *
 * NÃO conhece Runtime (attempts/topics) nem Assessment (scores/XP).
 * Quem chama dentro de uma $transaction repassa o `client` tx; fora dela,
 * usa o PrismaService.
 */

export type DbClient = Prisma.TransactionClient | PrismaService;

export type JourneyLessonState = 'READY' | 'CONTENT_PENDING' | 'COMPLETED';

export type NextLessonInfo = {
  lessonId: string;
  unitNumber: number;
  lessonNumber: number;
  title: string;
  /** Lesson sem Activities required ativas → CONTENT_PENDING. */
  contentPending: boolean;
};

export type CompleteActivityResult = {
  completionCreated: boolean;
  lessonId: string | null;
  lessonStatus: LessonStatus;
  lessonCompleted: boolean;
  courseCompleted: boolean;
  nextLesson: NextLessonInfo | null;
};

export type AvailableActivity = {
  id: string;
  title: string;
  estimatedMinutes: number;
  description: string | null;
};

export type LessonJourneyState = {
  state: JourneyLessonState;
  totalRequiredActivities: number;
  remainingRequiredActivities: number;
};

type CompletedLessonOutcome = {
  lessonStatus: LessonStatus;
  lessonCompleted: boolean;
  courseCompleted: boolean;
  nextLesson: NextLessonInfo | null;
};

type LessonWithCourse = Prisma.LessonGetPayload<{
  include: { unit: { include: { course: true } } };
}>;

@Injectable()
export class ProgressionService {
  private readonly logger = new Logger(ProgressionService.name);

  constructor(private readonly prisma: PrismaService) {}

  // ─────────────────────────────────────────────────────────────────────────────
  // Ponto de entrada do Runtime: conclusão de Activity + progressão.
  // Participa da MESMA $transaction da sessão quando `client` é repassado.
  // ─────────────────────────────────────────────────────────────────────────────
  async completeActivity(
    input: { userId: string; activityId: string; sessionId?: string | null },
    client: DbClient = this.prisma,
  ): Promise<CompleteActivityResult> {
    // 1) Registro durável e idempotente — @@unique([userId, activityId]).
    await client.activityCompletion.upsert({
      where: {
        userId_activityId: {
          userId: input.userId,
          activityId: input.activityId,
        },
      },
      create: {
        userId: input.userId,
        activityId: input.activityId,
        sessionId: input.sessionId ?? null,
      },
      update: {},
    });

    const activity = await client.activity.findUnique({
      where: { id: input.activityId },
      select: { id: true, lessonId: true },
    });
    if (!activity) throw new NotFoundException('Activity not found');

    // Atividade livre/recomendada (fora da trilha): conclusão registrada,
    // sem efeitos sobre Lessons/LearningState. Diferenciação explícita.
    if (!activity.lessonId) {
      return {
        completionCreated: true,
        lessonId: null,
        lessonStatus: LessonStatus.NOT_STARTED,
        lessonCompleted: false,
        courseCompleted: false,
        nextLesson: null,
      };
    }

    const lesson = await client.lesson.findUnique(lessonWithCourseFind(activity.lessonId));
    if (!lesson) throw new NotFoundException('Lesson not found');

    const outcome = await this.completeLessonInternal(input.userId, lesson, client, false);
    return {
      completionCreated: true,
      lessonId: lesson.id,
      lessonStatus: outcome.lessonStatus,
      lessonCompleted: outcome.lessonCompleted,
      courseCompleted: outcome.courseCompleted,
      nextLesson: outcome.nextLesson,
    };
  }

  /**
   * Conclusão de Lesson por critério explícito (endpoint legado
   * POST /learning/progress/:lessonId/complete). Nunca autoriza pular
   * conteúdo: CONTENT_PENDING / required pendentes → 409.
   */
  async completeLessonByCriteria(
    userId: string,
    lessonId: string,
    client: DbClient = this.prisma,
  ): Promise<CompleteActivityResult> {
    const lesson = await client.lesson.findUnique(lessonWithCourseFind(lessonId));
    if (!lesson) throw new NotFoundException('Lesson not found');

    const totalRequired = await client.activity.count({
      where: { lessonId: lesson.id, isRequired: true, isActive: true },
    });
    if (totalRequired === 0) {
      throw new HttpException(
        {
          code: 'LESSON_CONTENT_PENDING',
          lessonId,
          message: 'Lesson has no available activity.',
        },
        HttpStatus.CONFLICT,
      );
    }

    const allDone = await this.areAllRequiredCompleted(userId, lesson.id, client);
    if (!allDone) {
      throw new HttpException(
        {
          code: 'LESSON_NOT_COMPLETED',
          lessonId,
          message: 'Not all required activities of the lesson are completed.',
        },
        HttpStatus.CONFLICT,
      );
    }

    const outcome = await this.completeLessonInternal(userId, lesson, client, true);
    return {
      completionCreated: false,
      lessonId: lesson.id,
      lessonStatus: outcome.lessonStatus,
      lessonCompleted: outcome.lessonCompleted,
      courseCompleted: outcome.courseCompleted,
      nextLesson: outcome.nextLesson,
    };
  }
// ─────────────────────────────────────────────────────────────────────────────
  // Consultas usadas pelos endpoints (current-lesson / for-lesson).
  // ─────────────────────────────────────────────────────────────────────────────

  /** Próxima Activity required não-concluída da Lesson (ordem por `order`). */
  async getNextAvailableActivity(
    userId: string,
    lessonId: string,
    client: DbClient = this.prisma,
  ): Promise<AvailableActivity | null> {
    const required = await client.activity.findMany({
      where: { lessonId, isRequired: true, isActive: true },
      orderBy: { order: 'asc' },
      select: { id: true, title: true, estimatedMinutes: true, description: true },
    });
    if (required.length === 0) return null;

    const doneRows = await client.activityCompletion.findMany({
      where: { userId, activityId: { in: required.map((a) => a.id) } },
      select: { activityId: true },
    });
    const doneIds = new Set(doneRows.map((d) => d.activityId));
    const next = required.find((a) => !doneIds.has(a.id));
    return next
      ? {
          id: next.id,
          title: next.title,
          estimatedMinutes: next.estimatedMinutes,
          description: next.description,
        }
      : null;
  }

  /** Estado pedagógico da Lesson (READY / CONTENT_PENDING / COMPLETED). */
  async getLessonJourneyState(
    userId: string,
    lessonId: string,
    client: DbClient = this.prisma,
  ): Promise<LessonJourneyState> {
    const progress = await client.lessonProgress.findUnique({
      where: { userId_lessonId: { userId, lessonId } },
    });
    if (progress?.status === LessonStatus.COMPLETED) {
      return { state: 'COMPLETED', totalRequiredActivities: 0, remainingRequiredActivities: 0 };
    }

    const required = await client.activity.findMany({
      where: { lessonId, isRequired: true, isActive: true },
      orderBy: { order: 'asc' },
      select: { id: true },
    });
    const totalRequired = required.length;
    if (totalRequired === 0) {
      return { state: 'CONTENT_PENDING', totalRequiredActivities: 0, remainingRequiredActivities: 0 };
    }

    const doneRows = await client.activityCompletion.findMany({
      where: { userId, activityId: { in: required.map((a) => a.id) } },
      select: { activityId: true },
    });
    const remainingRequired = totalRequired - new Set(doneRows.map((d) => d.activityId)).size;
    return { state: 'READY', totalRequiredActivities: totalRequired, remainingRequiredActivities: remainingRequired };
  }

  /** Course completo somente quando TODAS as lessons publicadas estiverem COMPLETED. */
  async isCourseCompleted(
    userId: string,
    courseId: string,
    client: DbClient = this.prisma,
  ): Promise<boolean> {
    const published = await client.lesson.count({
      where: { unit: { courseId }, isPublished: true },
    });
    if (published === 0) return false;

    const completedPublished = await client.lessonProgress.count({
      where: {
        userId,
        status: LessonStatus.COMPLETED,
        lesson: { unit: { courseId }, isPublished: true },
      },
    });
    return completedPublished >= published;
  }

  /** Lesson possui pelo menos uma Activity required ativa. */
  async lessonHasContent(
    lessonId: string,
    client: DbClient = this.prisma,
  ): Promise<boolean> {
    const total = await client.activity.count({
      where: { lessonId, isRequired: true, isActive: true },
    });
    return total > 0;
  }
// ─────────────────────────────────────────────────────────────────────────────
  // Implementação interna.
  // ─────────────────────────────────────────────────────────────────────────────

  private async completeLessonInternal(
    userId: string,
    lesson: LessonWithCourse,
    client: DbClient,
    allRequiredCompleted: boolean,
  ): Promise<CompletedLessonOutcome> {
    const existing = await client.lessonProgress.findUnique({
      where: { userId_lessonId: { userId, lessonId: lesson.id } },
    });
    const wasCompleted = existing?.status === LessonStatus.COMPLETED;

    if (!wasCompleted) {
      const allDone =
        allRequiredCompleted ||
        (await this.areAllRequiredCompleted(userId, lesson.id, client));

      if (!allDone) {
        return {
          lessonStatus: existing?.status ?? LessonStatus.NOT_STARTED,
          lessonCompleted: false,
          courseCompleted: false,
          nextLesson: null,
        };
      }

      await client.lessonProgress.upsert({
        where: { userId_lessonId: { userId, lessonId: lesson.id } },
        create: {
          userId,
          lessonId: lesson.id,
          status: LessonStatus.COMPLETED,
          progress: 100,
          startedAt: existing?.startedAt ?? new Date(),
          completedAt: new Date(),
        },
        update: {
          status: LessonStatus.COMPLETED,
          progress: 100,
          completedAt: new Date(),
        },
      });
    }

    const state = await client.learningState.upsert({
      where: { userId },
      create: { userId },
      update: {},
    });

    if (!wasCompleted) {
      await client.learningState.update({
        where: { userId },
        data: {
          completedLessons: (state.completedLessons ?? 0) + 1,
          lastLessonAt: new Date(),
        },
      });
    }

    const courseCompleted = await this.isCourseCompleted(
      userId,
      lesson.unit.courseId,
      client,
    );

    let nextLesson: NextLessonInfo | null = null;
    // Avanço de posição idempotente: apenas quando a Lesson concluída está NA
    // posição atual (ou à frente) — nunca regride o ponteiro.
    if (!courseCompleted && this.shouldAdvance(lesson, state)) {
      const next = await this.resolveNextPosition(lesson, client);
      if (next) {
        const contentPending = !(await this.lessonHasContent(next.id, client));
        nextLesson = {
          lessonId: next.id,
          unitNumber: next.unitNumber,
          lessonNumber: next.lessonNumber,
          title: next.title,
          contentPending,
        };
        await client.learningState.update({
          where: { userId },
          data: {
            currentUnitNumber: next.unitNumber,
            currentLessonNumber: next.lessonNumber,
          },
        });
      }
    }

    return {
      lessonStatus: LessonStatus.COMPLETED,
      lessonCompleted: !wasCompleted,
      courseCompleted,
      nextLesson,
    };
  }
private async areAllRequiredCompleted(
    userId: string,
    lessonId: string,
    client: DbClient,
  ): Promise<boolean> {
    const total = await client.activity.count({
      where: { lessonId, isRequired: true, isActive: true },
    });
    if (total === 0) return false; // CONTENT_PENDING

    const done = await client.activityCompletion.count({
      where: {
        userId,
        activity: { lessonId, isRequired: true, isActive: true },
      },
    });
    return done >= total;
  }

  private shouldAdvance(
    lesson: { unit: { number: number }; number: number },
    current: { currentUnitNumber: number | null; currentLessonNumber: number | null },
  ): boolean {
    const currentUnit = current.currentUnitNumber ?? 1;
    const currentLesson = current.currentLessonNumber ?? 1;
    if (lesson.unit.number > currentUnit) return true;
    if (lesson.unit.number < currentUnit) return false;
    return lesson.number >= currentLesson;
  }

  private async resolveNextPosition(
    lesson: { id: string; unit: { courseId: string } },
    client: DbClient,
  ): Promise<{ id: string; unitNumber: number; lessonNumber: number; title: string } | null> {
    const ordered = await client.lesson.findMany({
      where: { unit: { courseId: lesson.unit.courseId } },
      orderBy: [{ unit: { number: 'asc' } }, { number: 'asc' }],
      select: {
        id: true,
        number: true,
        title: true,
        unit: { select: { number: true } },
      },
    });
    const idx = ordered.findIndex((l) => l.id === lesson.id);
    if (idx < 0) return null;
    const next = ordered[idx + 1];
    if (!next) return null;
    return {
      id: next.id,
      unitNumber: next.unit.number,
      lessonNumber: next.number,
      title: next.title,
    };
  }
}

function lessonWithCourseFind(id: string) {
  return {
    where: { id },
    include: { unit: { include: { course: true } } },
  };
}