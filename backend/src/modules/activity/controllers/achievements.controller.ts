import { Controller, Get, UseGuards, Request } from '@nestjs/common';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import type { AuthenticatedRequest } from '../../identity/interfaces';
import { PrismaService } from '../../../core/database/prisma';

@Controller('achievements')
@UseGuards(JwtAuthGuard)
export class AchievementsController {
  constructor(private readonly prisma: PrismaService) {}

  @Get()
  async getAchievements(@Request() req: AuthenticatedRequest) {
    const state = await this.prisma.learningState.findUnique({ where: { userId: req.user.id } });

    // Compute achievements from real data
    const sessions = await this.prisma.activitySession.findMany({
      where: { userId: req.user.id, status: 'COMPLETED' },
    });

    const achievements = [
      {
        id: 'first_activity',
        title: 'Primeira Atividade',
        description: 'Complete sua primeira atividade',
        icon: 'star',
        unlocked: sessions.length >= 1,
        progress: sessions.length >= 1 ? 100 : 0,
      },
      {
        id: 'streak_3',
        title: '3 Dias Seguidos',
        description: 'Mantenha uma sequência de 3 dias',
        icon: 'whatshot',
        unlocked: (state?.streak ?? 0) >= 3,
        progress: Math.min(((state?.streak ?? 0) / 3) * 100, 100),
      },
      {
        id: 'streak_7',
        title: '1 Semana',
        description: 'Mantenha uma sequência de 7 dias',
        icon: 'local_fire_department',
        unlocked: (state?.streak ?? 0) >= 7,
        progress: Math.min(((state?.streak ?? 0) / 7) * 100, 100),
      },
      {
        id: 'xp_100',
        title: '100 XP',
        description: 'Acumule 100 pontos de experiência',
        icon: 'bolt',
        unlocked: (state?.xp ?? 0) >= 100,
        progress: Math.min(((state?.xp ?? 0) / 100) * 100, 100),
      },
      {
        id: 'xp_500',
        title: '500 XP',
        description: 'Acumule 500 pontos de experiência',
        icon: 'rocket',
        unlocked: (state?.xp ?? 0) >= 500,
        progress: Math.min(((state?.xp ?? 0) / 500) * 100, 100),
      },
      {
        id: 'activities_10',
        title: 'Dedicado',
        description: 'Complete 10 atividades',
        icon: 'emoji_events',
        unlocked: sessions.length >= 10,
        progress: Math.min((sessions.length / 10) * 100, 100),
      },
    ];

    return achievements;
  }

  @Get('history')
  async getHistory(@Request() req: AuthenticatedRequest) {
    const sessions = await this.prisma.activitySession.findMany({
      where: { userId: req.user.id, status: 'COMPLETED' },
      orderBy: { finishedAt: 'desc' },
      take: 20,
      include: { activity: true },
    });

    return sessions.map(s => ({
      date: s.finishedAt?.toISOString() ?? s.createdAt.toISOString(),
      type: 'activity_completed',
      description: s.activity?.title ?? 'Atividade concluída',
      xp: s.durationSeconds ? Math.round(s.durationSeconds / 60) * 5 : 10,
    }));
  }
}