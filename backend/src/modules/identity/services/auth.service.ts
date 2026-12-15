import {
  ConflictException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';

import {
  RefreshTokenRepository,
  SessionRepository,
  UserRepository,
} from '../repositories';

import { RegisterDto } from '../dto/register.dto';
import { LoginDto } from '../dto/login.dto';
import { RefreshTokenDto } from '../dto/refresh-token.dto';
import { LogoutDto } from '../dto/logout.dto';

import {
  LoginResponse,
  RefreshResponse,
  UserResponse,
} from '../responses';

import { JwtPayload } from '../interfaces';

import { PasswordService } from './password.service';
import { JwtService } from './jwt.service';
import { RefreshTokenHashService } from './refresh-token-hash.service';

import { ProfileRepository } from '../../profile/repositories';

import { PrismaService } from '../../../core/database/prisma';
import { LearningRepository } from '../../learning/repositories';
import { CourseRepository } from '../../course/repositories';

@Injectable()
export class AuthService {
constructor(
  private readonly prisma: PrismaService,

  private readonly users: UserRepository,
  private readonly sessions: SessionRepository,
  private readonly refreshTokens: RefreshTokenRepository,

  private readonly profileRepository: ProfileRepository,
  private readonly learningRepository: LearningRepository,
  private readonly courseRepository: CourseRepository,
  private readonly passwordService: PasswordService,
  private readonly jwtService: JwtService,
  private readonly refreshTokenHash: RefreshTokenHashService,
) {}

async register(
  dto: RegisterDto,
): Promise<UserResponse> {
  const existingUser =
    await this.users.findByEmail(dto.email);

  if (existingUser) {
    throw new ConflictException(
      'Email already registered.',
    );
  }

  const passwordHash =
    await this.passwordService.hash(dto.password);
const defaultCourse =
  await this.courseRepository.findDefault();

if (!defaultCourse) {
  throw new ConflictException(
    'Default course not found.',
  );
}
  const user =
    await this.prisma.$transaction(
      async (tx) => {
        const user =
          await this.users.create(
            {
              email: dto.email,
              passwordHash,
              firstName: dto.firstName,
              lastName: dto.lastName,
              birthday: new Date(`${dto.birthday}T00:00:00.000Z`),
              gender: dto.gender,
            },
            tx,
          );

        await this.profileRepository.create(
          {
            userId: user.id,
            firstName: dto.firstName,
            lastName: dto.lastName,
            currentCourseId: defaultCourse.id,
          },
          tx,
        );
        await this.learningRepository.create(
  {
    userId: user.id,
  },
  tx,
);

        return user;
      },
    );

  return new UserResponse(user);
}

  async login(
    dto: LoginDto,
  ): Promise<LoginResponse> {
    const user =
      await this.users.findByEmail(dto.email);

    if (!user) {
      throw new UnauthorizedException(
        'Invalid credentials.',
      );
    }

    const valid =
      await this.passwordService.verify(
        user.passwordHash,
        dto.password,
      );

    if (!valid) {
      throw new UnauthorizedException(
        'Invalid credentials.',
      );
    }

    const session =
      await this.sessions.create({
        userId: user.id,
      });

    const payload: JwtPayload = {
      sub: user.id,
      email: user.email,
      sessionId: session.id,
    };

    const accessToken =
      await this.jwtService.generateAccessToken(
        payload,
      );

    const refreshToken =
      await this.jwtService.generateRefreshToken(
        payload,
      );

    const refreshTokenHash =
      this.refreshTokenHash.hash(
        refreshToken,
      );

    await this.refreshTokens.create({
      userId: user.id,
      sessionId: session.id,
      tokenHash: refreshTokenHash,
      expiresAt:
        this.jwtService.getRefreshTokenExpiresAt(),
    });

    return new LoginResponse(
      accessToken,
      refreshToken,
      new UserResponse(user),
    );
  }

  async refresh(
    dto: RefreshTokenDto,
  ): Promise<RefreshResponse> {
    let payload: JwtPayload;

    try {
      payload =
        await this.jwtService.verifyRefreshToken(
          dto.refreshToken,
        );
    } catch {
      throw new UnauthorizedException(
        'Invalid refresh token.',
      );
    }

    const tokenHash =
      this.refreshTokenHash.hash(
        dto.refreshToken,
      );

    const session =
      await this.refreshTokens.findByTokenHash(
        tokenHash,
      );

    if (!session) {
      throw new UnauthorizedException(
        'Refresh token not found.',
      );
    }

    if (session.revokedAt) {
      throw new UnauthorizedException(
        'Refresh token revoked.',
      );
    }

    if (session.expiresAt < new Date()) {
      throw new UnauthorizedException(
        'Refresh token expired.',
      );
    }

    if (session.userId !== payload.sub) {
      throw new UnauthorizedException(
        'Invalid refresh token.',
      );
    }

    const user =
      await this.users.findById(
        payload.sub,
      );

    if (!user) {
      throw new UnauthorizedException(
        'User not found.',
      );
    }

    await this.sessions.updateLastSeen(
      payload.sessionId,
    );

    await this.refreshTokens.revoke(
      session.id,
    );

    const newPayload: JwtPayload = {
      sub: user.id,
      email: user.email,
      sessionId: payload.sessionId,
    };

    const accessToken =
      await this.jwtService.generateAccessToken(
        newPayload,
      );

    const refreshToken =
      await this.jwtService.generateRefreshToken(
        newPayload,
      );

    const newRefreshTokenHash =
      this.refreshTokenHash.hash(
        refreshToken,
      );

    await this.refreshTokens.create({
      userId: user.id,
      sessionId: payload.sessionId,
      tokenHash: newRefreshTokenHash,
      expiresAt:
        this.jwtService.getRefreshTokenExpiresAt(),
    });

    return new RefreshResponse(
      accessToken,
      refreshToken,
    );
  }

  async logout(
    dto: LogoutDto,
  ): Promise<{ success: boolean }> {
    let payload: JwtPayload;

    try {
      payload =
        await this.jwtService.verifyRefreshToken(
          dto.refreshToken,
        );
    } catch {
      throw new UnauthorizedException(
        'Invalid refresh token.',
      );
    }

    const tokenHash =
      this.refreshTokenHash.hash(
        dto.refreshToken,
      );

    const session =
      await this.refreshTokens.findByTokenHash(
        tokenHash,
      );

    if (!session) {
      throw new UnauthorizedException(
        'Refresh token not found.',
      );
    }

    if (session.userId !== payload.sub) {
      throw new UnauthorizedException(
        'Invalid refresh token.',
      );
    }

    if (session.revokedAt) {
      return {
        success: true,
      };
    }

    await this.refreshTokens.revoke(
      session.id,
    );

    await this.sessions.revoke(
      payload.sessionId,
    );

    return {
      success: true,
    };
  }
}