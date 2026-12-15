import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class ProfileRepository {
  constructor(private readonly prisma: PrismaService) {}

  async findByUserId(userId: string) {
    return this.prisma.profile.findUnique({
      where: { userId },
    });
  }

  async findWithRelations(userId: string) {
    return this.prisma.profile.findUnique({
      where: { userId },
      include: {
        learningProfile: true,
        preferences: true,
      },
    });
  }

  async create(
    data: {
      userId: string;
      firstName?: string;
      lastName?: string;
      avatarUrl?: string;
      language?: string;
      currentCourseId?: string;
      timeZone?: string;
    },
    tx?: Prisma.TransactionClient,
  ) {
    const prisma = tx ?? this.prisma;
    return prisma.profile.create({ data });
  }

  async update(
    userId: string,
    data: {
      firstName?: string;
      lastName?: string;
      avatarUrl?: string;
      language?: string;
      nativeLanguage?: string;
      nativeVariant?: string;
      targetLanguage?: string;
      targetVariant?: string;
      goal?: string;
      dailyMinutes?: number;
      proficiencyLevel?: string;
      interests?: Prisma.InputJsonValue;
      avatarBackgroundColor?: string;
      country?: string;
      timeZone?: string;
      onboardingCompleted?: boolean;
      currentCourseId?: string;
    },
  ) {
    return this.prisma.profile.update({
      where: { userId },
      data,
    });
  }

  async upsertLearningProfile(
    userId: string,
    data: {
      learningStyle?: string;
      interactionStyle?: string;
      difficultyPreference?: string;
      feedbackStyle?: string;
      communicationStyle?: string;
    },
  ) {
    return this.prisma.learningProfile.upsert({
      where: { userId },
      create: { userId, ...data },
      update: data,
    });
  }

  async upsertPreferences(
    userId: string,
    data: {
      notificationsEnabled?: boolean;
      theme?: string;
      voiceSpeed?: number;
      microphoneEnabled?: boolean;
      speakerEnabled?: boolean;
    },
  ) {
    return this.prisma.preferences.upsert({
      where: { userId },
      create: { userId, ...data },
      update: data,
    });
  }

  async getLearningProfile(userId: string) {
    return this.prisma.learningProfile.findUnique({
      where: { userId },
    });
  }

  async getPreferences(userId: string) {
    return this.prisma.preferences.findUnique({
      where: { userId },
    });
  }
}
