import { Injectable } from '@nestjs/common';

import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class RefreshTokenRepository {
  constructor(
    private readonly prisma: PrismaService,
  ) { }

  async findById(id: string) {
    return this.prisma.refreshToken.findUnique({
      where: {
        id,
      },
    });
  }
  async findActiveBySessionId(sessionId: string) {
    return this.prisma.refreshToken.findMany({
      where: {
        sessionId,
        revokedAt: null,
      },
      orderBy: {
        createdAt: 'desc',
      },
    });
  }
  async findByTokenHash(tokenHash: string) {
    return this.prisma.refreshToken.findUnique({
      where: {
        tokenHash,
      },
    });
  }

  async findActiveByUserId(userId: string) {
    return this.prisma.refreshToken.findMany({
      where: {
        userId,
        revokedAt: null,
      },
      orderBy: {
        createdAt: 'desc',
      },
    });
  }

  async create(data: {
    tokenHash: string;
    expiresAt: Date;
    userId: string;
    sessionId: string;
  }) {
    return this.prisma.refreshToken.create({
      data,
    });
  }

  async revoke(id: string) {
    return this.prisma.refreshToken.update({
      where: {
        id,
      },
      data: {
        revokedAt: new Date(),
      },
    });
  }

  async revokeAllByUserId(userId: string) {
    return this.prisma.refreshToken.updateMany({
      where: {
        userId,
        revokedAt: null,
      },
      data: {
        revokedAt: new Date(),
      },
    });
  }

  async deleteExpired(referenceDate: Date = new Date()) {
    return this.prisma.refreshToken.deleteMany({
      where: {
        expiresAt: {
          lt: referenceDate,
        },
      },
    });
  }
}