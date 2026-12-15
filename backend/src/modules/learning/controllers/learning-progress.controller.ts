import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Put,
  UseGuards,
} from '@nestjs/common';

import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import { CurrentUser } from '../../identity/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../../identity/interfaces';

import { UpdateLearningProgressDto } from '../dto/update-learning-progress.dto';
import { LearningProgressService } from '../services';

@Controller('learning/progress')
@UseGuards(JwtAuthGuard)
export class LearningProgressController {
  constructor(
    private readonly service: LearningProgressService,
  ) {}

  @Get(':lessonId')
  async getProgress(
    @CurrentUser()
    user: AuthenticatedUser,

    @Param('lessonId')
    lessonId: string,
  ) {
    return this.service.getProgress(
      user.id,
      lessonId,
    );
  }

  @Post(':lessonId/start')
  async startLesson(
    @CurrentUser()
    user: AuthenticatedUser,

    @Param('lessonId')
    lessonId: string,
  ) {
    return this.service.startLesson(
      user.id,
      lessonId,
    );
  }

  @Put(':lessonId')
  async updateProgress(
    @CurrentUser()
    user: AuthenticatedUser,

    @Param('lessonId')
    lessonId: string,

    @Body()
    dto: UpdateLearningProgressDto,
  ) {
    return this.service.updateProgress(
      user.id,
      lessonId,
      dto,
    );
  }

  @Post(':lessonId/complete')
  async completeLesson(
    @CurrentUser()
    user: AuthenticatedUser,

    @Param('lessonId')
    lessonId: string,
  ) {
    return this.service.completeLesson(
      user.id,
      lessonId,
    );
  }
}