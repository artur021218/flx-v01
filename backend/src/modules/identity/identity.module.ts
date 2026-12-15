import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { JwtModule } from '@nestjs/jwt';

import { JwtStrategy } from './strategies/jwt.strategy';

import { ProfileModule } from '../profile/profile.module';
import { LearningModule } from '../learning/learning.module';
import { CourseModule } from '../course/course.module';

import {
  AuthController,
  UsersController,
} from './controllers';

import {
  RefreshTokenRepository,
  SessionRepository,
  UserRepository,
} from './repositories';

import {
  AuthService,
  JwtService,
  PasswordService,
  RefreshTokenHashService,
} from './services';

@Module({
 imports: [
  ConfigModule,
  ProfileModule,
  LearningModule,
  CourseModule,

  JwtModule.registerAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        secret: config.getOrThrow<string>('jwt.secret'),
        signOptions: {
          expiresIn: config.getOrThrow<string>(
            'jwt.expiresIn',
          ) as any,
        },
      }),
    }),
  ],

  controllers: [
    AuthController,
    UsersController,
  ],

  providers: [
    UserRepository,
    SessionRepository,
    RefreshTokenRepository,
    PasswordService,
    JwtService,
    RefreshTokenHashService,
    AuthService,
    JwtStrategy,
  ],

  exports: [
    UserRepository,
    SessionRepository,
    RefreshTokenRepository,
    PasswordService,
    JwtService,
    AuthService,
  ],
})
export class IdentityModule {}