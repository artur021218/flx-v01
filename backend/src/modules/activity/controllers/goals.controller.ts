import { Controller, Get, UseGuards, Request } from '@nestjs/common';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import type { AuthenticatedRequest } from '../../identity/interfaces';
import { PrismaService } from '../../../core/database/prisma';
import { StreakService } from '../services/streak.service';

@Controller()
@UseGuards(JwtAuthGuard)
export class GoalsController {
  constructor(
    private readonly prisma: PrismaService,
    private readonly streakService: StreakService,
  ) {}

  @Get('goals/current')
  async getGoals(@Request() req: AuthenticatedRequest) {
    const profile = await this.prisma.profile.findUnique({ where: { userId: req.user.id } });
    const sessions = await this.prisma.activitySession.findMany({
      where: { userId: req.user.id, status: 'COMPLETED' },
      orderBy: { finishedAt: 'desc' },
    });

    const today = new Date();
    const weekStart = new Date(today);
    weekStart.setDate(today.getDate() - today.getDay());

    const sessionsThisWeek = sessions.filter(s => s.finishedAt && s.finishedAt >= weekStart);
    const weeklyMinutes = sessionsThisWeek.reduce((acc, s) => acc + (s.durationSeconds ?? 0) / 60, 0);

    return {
      dailyMinutes: profile?.dailyMinutes ?? 0,
      weeklyGoal: 90,
      weeklyCompleted: Math.round(weeklyMinutes),
      monthlyGoal: 360,
      monthlyCompleted: Math.round(weeklyMinutes * 4),
    };
  }

  @Get('streak')
  async getStreak(@Request() req: AuthenticatedRequest) {
    const streak = await this.streakService.getSummary(req.user.id);
    return {
      current: streak.current,
      longest: streak.longest,
      lastActivity: streak.lastActivity?.toISOString(),
    };
  }
}