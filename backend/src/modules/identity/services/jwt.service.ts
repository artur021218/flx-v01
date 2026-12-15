import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService as NestJwtService } from '@nestjs/jwt';

import { JwtPayload } from '../interfaces';

@Injectable()
export class JwtService {
  constructor(
    private readonly jwt: NestJwtService,
    private readonly config: ConfigService,
  ) {}

  async generateAccessToken(
    payload: JwtPayload,
  ): Promise<string> {
    return this.jwt.signAsync(payload, {
      secret: this.config.getOrThrow<string>(
        'jwt.secret',
      ),
      expiresIn: this.config.getOrThrow<string>(
        'jwt.expiresIn',
      ) as any,
    });
  }

  async generateRefreshToken(
    payload: JwtPayload,
  ): Promise<string> {
    return this.jwt.signAsync(payload, {
      secret: this.config.getOrThrow<string>(
        'jwt.refreshSecret',
      ),
      expiresIn: this.config.getOrThrow<string>(
        'jwt.refreshExpiresIn',
      ) as any,
    });
  }

  async verifyAccessToken(
    token: string,
  ): Promise<JwtPayload> {
    return this.jwt.verifyAsync<JwtPayload>(
      token,
      {
        secret: this.config.getOrThrow<string>(
          'jwt.secret',
        ),
      },
    );
  }

  async verifyRefreshToken(
    token: string,
  ): Promise<JwtPayload> {
    return this.jwt.verifyAsync<JwtPayload>(
      token,
      {
        secret: this.config.getOrThrow<string>(
          'jwt.refreshSecret',
        ),
      },
    );
  }

  getAccessTokenExpiresAt(): Date {
    return this.calculateExpiration(
      this.config.getOrThrow<string>(
        'jwt.expiresIn',
      ),
    );
  }

  getRefreshTokenExpiresAt(): Date {
    return this.calculateExpiration(
      this.config.getOrThrow<string>(
        'jwt.refreshExpiresIn',
      ),
    );
  }

  private calculateExpiration(
    expiresIn: string,
  ): Date {
    const now = new Date();

    if (expiresIn.endsWith('d')) {
      now.setDate(
        now.getDate() + parseInt(expiresIn, 10),
      );
      return now;
    }

    if (expiresIn.endsWith('h')) {
      now.setHours(
        now.getHours() + parseInt(expiresIn, 10),
      );
      return now;
    }

    if (expiresIn.endsWith('m')) {
      now.setMinutes(
        now.getMinutes() + parseInt(expiresIn, 10),
      );
      return now;
    }

    if (expiresIn.endsWith('s')) {
      now.setSeconds(
        now.getSeconds() + parseInt(expiresIn, 10),
      );
      return now;
    }

    throw new Error(
      `Unsupported expiration format: ${expiresIn}`,
    );
  }
}