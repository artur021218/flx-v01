import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../core/database/prisma';

export interface StreakSummary {
  current: number;
  longest: number;
  lastActivity: Date | null;
  studyDates: Date[];
}

@Injectable()
export class StreakService {
  constructor(private readonly prisma: PrismaService) {}

  async getSummary(userId: string): Promise<StreakSummary> {
    const sessions = await this.prisma.activitySession.findMany({
      where: {
        userId,
        status: 'COMPLETED',
        finishedAt: { not: null },
      },
      select: {
        finishedAt: true,
      },
      orderBy: {
        finishedAt: 'desc',
      },
    });

    const studyDates = uniqueCalendarDays(
      sessions
        .map((session) => session.finishedAt)
        .filter((value): value is Date => value instanceof Date),
    );

    const lastActivity = studyDates[0] ?? null;

    return {
      current: calculateCurrentStreak(studyDates),
      longest: calculateLongestStreak(studyDates),
      lastActivity,
      studyDates,
    };
  }
}

export function uniqueCalendarDays(dates: Date[]): Date[] {
  const unique = new Map<string, Date>();

  for (const date of dates) {
    const normalized = startOfDay(date);
    unique.set(normalized.toISOString(), normalized);
  }

  return Array.from(unique.values()).sort(
    (left, right) => right.getTime() - left.getTime(),
  );
}

export function calculateCurrentStreak(studyDates: Date[], now: Date = new Date()): number {
  if (studyDates.length === 0) {
    return 0;
  }

  const today = startOfDay(now);
  const yesterday = addDays(today, -1);
  const first = startOfDay(studyDates[0]);

  if (first.getTime() !== today.getTime() && first.getTime() !== yesterday.getTime()) {
    return 0;
  }

  let streak = 1;
  let previous = first;

  for (let index = 1; index < studyDates.length; index += 1) {
    const candidate = startOfDay(studyDates[index]);
    const expected = addDays(previous, -1);

    if (candidate.getTime() !== expected.getTime()) {
      break;
    }

    streak += 1;
    previous = candidate;
  }

  return streak;
}

export function calculateLongestStreak(studyDates: Date[]): number {
  if (studyDates.length === 0) {
    return 0;
  }

  let longest = 1;
  let current = 1;

  for (let index = 1; index < studyDates.length; index += 1) {
    const previous = startOfDay(studyDates[index - 1]);
    const currentDate = startOfDay(studyDates[index]);
    const expected = addDays(previous, -1);

    if (currentDate.getTime() === expected.getTime()) {
      current += 1;
      longest = Math.max(longest, current);
      continue;
    }

    current = 1;
  }

  return longest;
}

function startOfDay(date: Date): Date {
  const normalized = new Date(date);
  normalized.setHours(0, 0, 0, 0);
  return normalized;
}

function addDays(date: Date, amount: number): Date {
  const result = new Date(date);
  result.setDate(result.getDate() + amount);
  return result;
}