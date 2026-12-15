import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';

import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class LearningRepository {
  constructor(
    private readonly prisma: PrismaService,
  ) {}

  async findByUserId(userId: string) {
    return this.prisma.learningState.findUnique({
      where: {
        userId,
      },
    });
  }

  async create(
    data: {
      userId: string;
    },
    tx?: Prisma.TransactionClient,
  ) {
    const prisma = tx ?? this.prisma;

    return prisma.learningState.create({
      data,
    });
  }

  async update(
  userId: string,
  data: Prisma.LearningStateUpdateInput,
) {
  return this.prisma.learningState.update({
    where: {
      userId,
    },
    data,
  });
}
}