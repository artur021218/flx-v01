import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../core/database/prisma';

/**
 * TimeMetricsService — métricas de tempo de aprendizagem.
 *
 * Três métricas distintas:
 *   1. speechSeconds            → Σ RuntimeAttempt.durationMs / 1000 (fala real);
 *   2. exerciseSeconds          → janelas ativas de dedicação à activity;
 *   3. sessionActiveSeconds     → janelas ativas dentro da sessão.
 *
 * `ActivitySession.durationSeconds` (lifecycle = finishedAt - startedAt) é
 * PRESERVADO e NÃO é usado como base destas métricas.
 *
 * Regra de idle centralizada:
 *   IDLE_THRESHOLD_MS = 15 minutos.
 *   gap <= threshold → intervalo ativo (conta);
 *   gap >  threshold → intervalo ocioso (não conta).
 */

export const IDLE_THRESHOLD_MS = 15 * 60 * 1000; // 15 minutos — regra central

export interface AttemptLikePoint {
  startedAt: Date | null;
  createdAt: Date;
  durationMs: number | null;
}

export interface SessionLikeForTime {
  id: string;
  startedAt: Date | null;
  finishedAt: Date | null;
  lastActiveAt: Date | null;
}

/**
 * Início da gravação do attempt.
 * Preferência: valor real persistido (`startedAt`).
 * Fallback documentado: `createdAt - durationMs` (não inventa timestamp
 * histórico para DADOS antigos; apenas deriva quando o campo é null em
 * operações/leituras novas). Nunca substitui `durationMs`.
 */
export function deriveAttemptStart(attempt: AttemptLikePoint): Date | null {
  if (attempt.startedAt) return attempt.startedAt;
  const durationMs = attempt.durationMs ?? 0;
  if (durationMs <= 0) return null;
  return new Date(attempt.createdAt.getTime() - durationMs);
}

/**
 * Janelas ativas a partir de pontos de atividade em ordem cronológica.
 * Um novo grupo começa quando o gap entre pontos consecutivos > threshold.
 */
export function computeActiveWindows(
  points: Date[],
  thresholdMs: number = IDLE_THRESHOLD_MS,
): Array<{ start: Date; end: Date }> {
  const sorted = [...points]
    .filter((p) => p != null && !Number.isNaN(p.getTime()))
    .sort((a, b) => a.getTime() - b.getTime());

  const windows: Array<{ start: Date; end: Date }> = [];
  for (const point of sorted) {
    const last = windows[windows.length - 1];
    if (last && point.getTime() - last.end.getTime() <= thresholdMs) {
      last.end = point;
    } else {
      windows.push({ start: point, end: point });
    }
  }
  return windows;
}

/** Soma (em segundos) dos intervalos ativos. */
export function sumActiveSeconds(
  points: Date[],
  thresholdMs: number = IDLE_THRESHOLD_MS,
): number {
  return computeActiveWindows(points, thresholdMs).reduce(
    (acc, window) => acc + Math.round((window.end.getTime() - window.start.getTime()) / 1000),
    0,
  );
}

/** Constrói os pontos de atividade da sessão. */
export function buildSessionActivityPoints(
  session: SessionLikeForTime,
  attempts: AttemptLikePoint[],
): Date[] {
  const points: Date[] = [];
  if (session.startedAt) points.push(session.startedAt);
  for (const attempt of attempts) {
    const start = deriveAttemptStart(attempt);
    if (start) points.push(start);
    points.push(attempt.createdAt);
  }
  if (session.lastActiveAt) points.push(session.lastActiveAt);
  else if (session.finishedAt) points.push(session.finishedAt);
  return points;
}
@Injectable()
export class TimeMetricsService {
  constructor(private readonly prisma: PrismaService) {}

  /** speechSeconds de uma sessão — Σ durationMs / 1000, sem dupla contagem. */
  async speechSecondsForSession(sessionId: string): Promise<number> {
    const attempts = await this.prisma.runtimeAttempt.findMany({
      where: { sessionId },
      select: { durationMs: true },
    });
    return this.sumSpeechSeconds(attempts.map((a) => a.durationMs));
  }

  async exerciseSecondsForSession(
    session: SessionLikeForTime,
    attempts: AttemptLikePoint[],
  ): Promise<number> {
    return sumActiveSeconds(buildSessionActivityPoints(session, attempts));
  }

  async sessionActiveSecondsForSession(
    session: SessionLikeForTime,
    attempts: AttemptLikePoint[],
  ): Promise<number> {
    return sumActiveSeconds(buildSessionActivityPoints(session, attempts));
  }

  async getSessionAttempts(sessionId: string): Promise<AttemptLikePoint[]> {
    return this.prisma.runtimeAttempt.findMany({
      where: { sessionId },
      orderBy: { createdAt: 'asc' },
      select: { startedAt: true, createdAt: true, durationMs: true },
    });
  }

  async getSessionForTime(sessionId: string): Promise<SessionLikeForTime | null> {
    return this.prisma.activitySession.findUnique({
      where: { id: sessionId },
      select: { id: true, startedAt: true, finishedAt: true, lastActiveAt: true },
    });
  }

  /**
   * Métricas do dia (sessões COMPLETED a partir de `dayStart`).
   * Critério idêntico ao de `todayMinutes` (progress), para consistência.
   */
  async getDayMetrics(
    userId: string,
    dayStart: Date,
  ): Promise<{ speechSeconds: number; exerciseSeconds: number; sessionActiveSeconds: number }> {
    const sessions = await this.prisma.activitySession.findMany({
      where: { userId, status: 'COMPLETED', finishedAt: { gte: dayStart } },
      select: {
        id: true,
        startedAt: true,
        finishedAt: true,
        lastActiveAt: true,
        attempts: { orderBy: { createdAt: 'asc' }, select: { startedAt: true, createdAt: true, durationMs: true } },
      },
    });

    let speechSeconds = 0;
    let exerciseSeconds = 0;
    let sessionActiveSeconds = 0;

    for (const session of sessions) {
      speechSeconds += this.sumSpeechSeconds(session.attempts.map((a) => a.durationMs));
      const points = buildSessionActivityPoints(session, session.attempts);
      exerciseSeconds += sumActiveSeconds(points);
      sessionActiveSeconds += sumActiveSeconds(points);
    }

    return {
      speechSeconds: Math.round(speechSeconds),
      exerciseSeconds: Math.round(exerciseSeconds),
      sessionActiveSeconds: Math.round(sessionActiveSeconds),
    };
  }

  private sumSpeechSeconds(durationsMs: Array<number | null>): number {
    let totalMs = 0;
    for (const ms of durationsMs) {
      totalMs += Math.max(ms ?? 0, 0);
    }
    return totalMs / 1000;
  }
}