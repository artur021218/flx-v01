import { Controller, Get, UseGuards, Request } from '@nestjs/common';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import type { AuthenticatedRequest } from '../../identity/interfaces';
import { PrismaService } from '../../../core/database/prisma';
import { StreakService } from '../services/streak.service';
import { TimeMetricsService } from '../services/time-metrics.service';

@Controller('progress')
@UseGuards(JwtAuthGuard)
export class ProgressController {
  constructor(
    private readonly prisma: PrismaService,
    private readonly streakService: StreakService,
    private readonly timeMetricsService: TimeMetricsService,
  ) {}

  @Get()
  async getProgress(@Request() req: AuthenticatedRequest) {
    const userId = req.user.id;

    const state = await this.prisma.learningState.findUnique({ where: { userId } });

    const competencies = await this.prisma.competencyProgress.findMany({
      where: { userId },
    });

    // Meta diária ancorada no Profile persistido (não fabricada).
    const profile = await this.prisma.profile.findUnique({
      where: { userId },
    });

    // Tempo estudado hoje = soma real das sessões concluídas no dia corrente.
    const todayStart = new Date();
    todayStart.setHours(0, 0, 0, 0);

    const todaySessions = await this.prisma.activitySession.findMany({
      where: {
        userId,
        status: 'COMPLETED',
        finishedAt: { gte: todayStart },
      },
    });
    const todayMinutes = todaySessions.reduce(
      (acc, s) => acc + Math.round((s.durationSeconds ?? 0) / 60),
      0,
    );

    const sessions = await this.prisma.activitySession.findMany({
      where: { userId, status: 'COMPLETED' },
      orderBy: { finishedAt: 'desc' },
      take: 5,
      include: { activity: true, assessments: { take: 1 } },
    });

    const streak = await this.streakService.getSummary(userId);

    // Métricas de tempo de aprendizagem (B11-A) — janelas ativas, em segundos.
    const dayTime = await this.timeMetricsService.getDayMetrics(userId, todayStart);

    return {
      xp: state?.xp ?? 0,
      level: state ? getLevel(state.xp) : 'A1',
      streak: streak.current,
      dailyGoal: profile?.dailyMinutes ?? 0,
      todayMinutes,
      studyMinutes: sessions.reduce((acc, s) => acc + (s.durationSeconds ?? 0) / 60, 0),
      speechSecondsToday: dayTime.speechSeconds,
      exerciseSecondsToday: dayTime.exerciseSeconds,
      sessionActiveSecondsToday: dayTime.sessionActiveSeconds,
      weeklyGoal: 90,
      weeklyCompleted: Math.min(sessions.length * 10, 90),
      competencies: competencies.map(c => ({
        id: c.competencyId,
        score: c.currentScore ?? 0,
        previousScore: c.previousScore ?? 0,
      })),
      lastActivities: sessions.map(s => ({
        id: s.id,
        title: s.activity?.title ?? '',
        score: s.assessments[0]?.overallScore ?? 0,
        date: s.finishedAt?.toISOString(),
      })),
    };
  }

  @Get('competencies')
  async getCompetencies(@Request() req: AuthenticatedRequest) {
    const competencies = await this.prisma.competencyProgress.findMany({
      where: { userId: req.user.id },
    });

    const allCompetencies = [
      { id: 'Speaking', label: 'Conversação' },
      { id: 'Listening', label: 'Compreensão' },
      { id: 'Vocabulary', label: 'Vocabulário' },
      { id: 'Grammar', label: 'Gramática' },
      { id: 'Pronunciation', label: 'Pronúncia' },
    ];

    return allCompetencies.map(def => {
      const prog = competencies.find(c => c.competencyId === def.id);
      return {
        id: def.id,
        name: def.label,
        score: prog?.currentScore ?? 0,
        previousScore: prog?.previousScore ?? 0,
        history: [],
      };
    });
  }
}

function getLevel(xp: number): string {
  if (xp < 500) return 'A1';
  if (xp < 1500) return 'A2';
  if (xp < 3000) return 'B1';
  if (xp < 5000) return 'B2';
  if (xp < 7500) return 'C1';
  return 'C2';
}