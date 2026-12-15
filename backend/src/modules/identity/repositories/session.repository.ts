import { Injectable } from '@nestjs/common';

import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class SessionRepository {
  constructor(
    private readonly prisma: PrismaService,
  ) {}

  async findById(id: string) {
    return this.prisma.session.findUnique({
      where: {
        id,
      },
    });
  }

  async findActiveByUserId(userId: string) {
    return this.prisma.session.findMany({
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
    userId: string;
    deviceId?: string;
    deviceName?: string;
    deviceType?: string;
    platform?: string;
    operatingSystem?: string;
    browser?: string;
    appVersion?: string;
    ipAddress?: string;
    country?: string;
    region?: string;
    city?: string;
  }) {
    return this.prisma.session.create({
      data,
    });
  }

  async updateLastSeen(id: string) {
    return this.prisma.session.update({
      where: {
        id,
      },
      data: {
        lastSeenAt: new Date(),
      },
    });
  }

  async revoke(id: string) {
    return this.prisma.session.update({
      where: {
        id,
      },
      data: {
        revokedAt: new Date(),
      },
    });
  }

  async revokeAllByUserId(userId: string) {
    return this.prisma.session.updateMany({
      where: {
        userId,
        revokedAt: null,
      },
      data: {
        revokedAt: new Date(),
      },
    });
  }
}