import { ProfileModule } from '../profile/profile.module';
import { CourseModule } from '../course/course.module';

import { Module } from '@nestjs/common';
import { ContentModule } from '../content/content.module';

import {
  LearningController,
  LearningProgressController,
} from './controllers';
import {
  LearningRepository,
  LearningProgressRepository,
} from './repositories';
import {
  LearningService,
  LearningSessionService,
  LearningProgressService,
  ProgressionService,
} from './services';
import { LearningSessionAssembler } from './assemblers';

@Module({
  imports: [
     ContentModule,
  ProfileModule,
  CourseModule,
  ],

  controllers: [
    LearningController,
    LearningProgressController,
  ],

  providers: [
    LearningRepository,
    LearningProgressRepository,
    LearningService,
    LearningSessionService,
    LearningProgressService,
    ProgressionService,
    LearningSessionAssembler,
  ],

  exports: [
    LearningRepository,
    LearningProgressRepository,
    LearningService,
    LearningSessionService,
    LearningProgressService,
    ProgressionService,
  ],
})
export class LearningModule {}