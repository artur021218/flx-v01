import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class RuntimeRepository {
  constructor(private readonly prisma: PrismaService) {}

  async getSessionWithTopics(sessionId: string) {
    return this.prisma.activitySession.findUnique({
      where: { id: sessionId },
      include: {
        activity: {
          include: { topics: { orderBy: { sequence: 'asc' } } },
        },
        runtimeStates: true,
        attempts: { orderBy: { createdAt: 'desc' } },
      },
    });
  }

  async getOrCreateState(sessionId: string, tx?: Prisma.TransactionClient) {
    const prisma = tx ?? this.prisma;

    return prisma.runtimeState.upsert({
      where: { sessionId },
      create: { sessionId, currentTopic: 1, status: 'ACTIVE' },
      update: {},
    });
  }

  async saveAttempt(
    data: {
      sessionId: string;
      topicId: string;
      transcript: string;
      durationMs: number;
      confidence?: number;
      startedAt?: Date;
    },
    tx?: Prisma.TransactionClient,
  ) {
    const prisma = tx ?? this.prisma;

    return prisma.runtimeAttempt.create({ data: { ...data, confidence: data.confidence, startedAt: data.startedAt ?? null } });
  }

  /** Heartbeat de atividade real (interação) da sessão. */
  async touchLastActive(sessionId: string, tx?: Prisma.TransactionClient) {
    const prisma = tx ?? this.prisma;

    return prisma.activitySession.update({
      where: { id: sessionId },
      data: { lastActiveAt: new Date() },
    });
  }

  async updateState(
    sessionId: string,
    data: { currentTopic?: number; completedTopics?: number; status?: string },
    tx?: Prisma.TransactionClient,
  ) {
    const prisma = tx ?? this.prisma;

    return prisma.runtimeState.update({ where: { sessionId }, data });
  }

  async finishSession(sessionId: string, tx?: Prisma.TransactionClient) {
    const prisma = tx ?? this.prisma;

    const existing = await prisma.activitySession.findUnique({
      where: { id: sessionId },
      select: { startedAt: true, status: true, finishedAt: true, durationSeconds: true },
    });

    const now = new Date();
    const durationSeconds = existing?.startedAt
      ? Math.floor((now.getTime() - existing.startedAt.getTime()) / 1000)
      : null;

    return prisma.activitySession.update({
      where: { id: sessionId },
      data: {
        status: 'COMPLETED',
        finishedAt: now,
        durationSeconds,
      },
    });
  }
}