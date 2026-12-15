import { Controller, Post, Param, UseGuards, Request, NotFoundException } from '@nestjs/common';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import type { AuthenticatedRequest } from '../../identity/interfaces';
import { PrismaService } from '../../../core/database/prisma';
import { calculateActivityXp } from '../services/assessment.service';
import { TimeMetricsService } from '../services/time-metrics.service';
import { generateRecommendationDecision } from '../services/recommendation.service';

@Controller('activity-session')
@UseGuards(JwtAuthGuard)
export class SummaryController {
  constructor(
    private readonly prisma: PrismaService,
    private readonly timeMetricsService: TimeMetricsService,
  ) {}

  @Post(':id/summary')
  async getSummary(@Request() req: AuthenticatedRequest, @Param('id') id: string) {
    const session = await this.prisma.activitySession.findUnique({
      where: { id },
      include: {
        activity: true,
        assessments: { take: 1, orderBy: { createdAt: 'desc' } },
      },
    });
    if (!session) throw new NotFoundException('Session not found');
    if (session.userId !== req.user.id) throw new NotFoundException('Session not found');

    const assessment = session.assessments[0];
    const [learningState, sessionTime, attempts] = await Promise.all([
      this.prisma.learningState.findUnique({
        where: { userId: req.user.id },
      }),
      this.timeMetricsService.getSessionForTime(id),
      this.timeMetricsService.getSessionAttempts(id),
    ]);

    const speechSeconds = await this.timeMetricsService.speechSecondsForSession(id);
    const exerciseSeconds = sessionTime
      ? await this.timeMetricsService.exerciseSecondsForSession(sessionTime, attempts)
      : 0;
    const sessionActiveSeconds = sessionTime
      ? await this.timeMetricsService.sessionActiveSecondsForSession(sessionTime, attempts)
      : 0;

    const competencies = assessment
      ? [
          { name: 'Fluência', score: assessment.fluencyScore },
          { name: 'Pronúncia', score: assessment.pronunciationScore },
          { name: 'Gramática', score: assessment.grammarScore },
          { name: 'Vocabulário', score: assessment.vocabularyScore },
        ].filter(
          (competency): competency is { name: string; score: number } =>
            competency.score != null,
        )
      : [];

    const activityXp = calculateActivityXp(assessment?.overallScore ?? null);

    // B16-F — Continuidade adaptativa (aditiva e backward-compatible).
    // O Backend é a ÚNICA fonte dos thresholds: o `generateRecommendationDecision`
    // decide entre START/REINFORCE/CONTINUE/ADVANCE a partir do `overallScore`.
    // O Mobile apenas interpreta `suggestedState` (nunca recalcula thresholds).
    // NENHUMA nova ActivitySession é criada aqui (nem em GET, nem no load).
    // NENHUMA regressão ao ActivityCompletion anterior é feita.
    const decision = generateRecommendationDecision({
      overallScore: assessment?.overallScore ?? null,
      fluencyScore: assessment?.fluencyScore ?? null,
      pronunciationScore: assessment?.pronunciationScore ?? null,
      vocabularyScore: assessment?.vocabularyScore ?? null,
      grammarScore: assessment?.grammarScore ?? null,
    });

    return {
      sessionId: session.id,
      duration: session.durationSeconds,
      speechSeconds,
      exerciseSeconds,
      sessionActiveSeconds,
      xp: activityXp,
      totalXp: learningState?.xp ?? 0,
      topicsCompleted: session.runtimePosition ? parseInt(session.runtimePosition) : 0,
      overallScore: assessment?.overallScore ?? null,
      competencies,
      // B16-F: continuidade adaptativa.
      // REINFORCE expõe a `retryActivityId` = Activity da sessão original, para
      // que o Mobile a reutilize no POST /activity-session apenas quando o
      // aluno tocar explicitamente em "Praticar novamente".
      suggestedState: decision.type,
      retryActivityId: decision.type === 'REINFORCE' ? session.activityId : null,
    };
  }
}