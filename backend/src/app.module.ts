import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';

import { RuntimeModule } from './modules/runtime/runtime.module';
import { SpeechModule } from './modules/speech';
import { PronunciationPocModule } from './modules/pronunciation-poc/pronunciation-poc.module';

import {
  appConfig,
  databaseConfig,
  jwtConfig,
  validationSchema,
} from './core/config';

import { DatabaseModule } from './core/database/database.module';
import { HealthModule } from './modules/health/health.module';
import { IdentityModule } from './modules/identity';
import { ProfileModule } from './modules/profile/profile.module';
import { LearningModule } from './modules/learning/learning.module';
import { ActivityModule } from './modules/activity/activity.module';
import { CourseModule } from './modules/course/course.module';
import { ContentModule } from './modules/content/content.module';
import { SystemModule } from './modules/system/system.module';
import { AppVersionModule } from './modules/app_version/app_version.module';

@Module({
  imports: [
    ActivityModule,
    ConfigModule.forRoot({
      isGlobal: true,
      cache: true,
      expandVariables: true,
      load: [appConfig, databaseConfig, jwtConfig],
      validationSchema,
      envFilePath: [`.env.${process.env.NODE_ENV ?? 'development'}`, '.env'],
    }),

    DatabaseModule,
    HealthModule,
    IdentityModule,
    ProfileModule,
    LearningModule,
    CourseModule,
    ContentModule,
    SystemModule,
    AppVersionModule,
    RuntimeModule,
    SpeechModule,
    PronunciationPocModule,
  ],
})
export class AppModule {}
