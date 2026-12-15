import { Injectable } from '@nestjs/common';

import { PrismaService } from '../../../core/database/prisma';

import { Prisma, PrismaClient } from '@prisma/client';

@Injectable()
export class UserRepository {
  constructor(
    private readonly prisma: PrismaService,
  ) {}

  async findById(id: string) {
    return this.prisma.user.findUnique({
      where: {
        id,
      },
    });
  }

  async findByEmail(email: string) {
    return this.prisma.user.findUnique({
      where: {
        email,
      },
    });
  }

async create(
  data: {
    email: string;
    passwordHash: string;
    firstName?: string;
    lastName?: string;
    birthday?: Date;
    gender?: string;
  },
  tx?: Prisma.TransactionClient,
) {
  const prisma = tx ?? this.prisma;

  return prisma.user.create({
    data,
  });
}
}