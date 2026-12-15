import { Injectable } from '@nestjs/common';
import { LessonStatus, Prisma } from '@prisma/client';

import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class LearningProgressRepository {
  constructor(
    private readonly prisma: PrismaService,
  ) {}

  async findByUserAndLesson(
    userId: string,
    lessonId: string,
  ) {
    return this.prisma.lessonProgress.findUnique({
      where: {
        userId_lessonId: {
          userId,
          lessonId,
        },
      },
    });
  }

  async create(
    data: {
      userId: string;
      lessonId: string;
    },
    tx?: Prisma.TransactionClient,
  ) {
    const prisma = tx ?? this.prisma;

    return prisma.lessonProgress.create({
      data,
    });
  }

  async update(
    userId: string,
    lessonId: string,
    data: {
      status?: LessonStatus;
      progress?: number;
      currentDialogue?: number | null;
      currentExercise?: number | null;
      startedAt?: Date | null;
      completedAt?: Date | null;
    },
  ) {
    return this.prisma.lessonProgress.update({
      where: {
        userId_lessonId: {
          userId,
          lessonId,
        },
      },
      data,
    });
  }

  async findOrCreate(
    userId: string,
    lessonId: string,
  ) {
    const existing =
      await this.findByUserAndLesson(
        userId,
        lessonId,
      );

    if (existing) {
      return existing;
    }

    return this.create({
      userId,
      lessonId,
    });
  }
}