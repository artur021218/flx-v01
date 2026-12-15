import {
  Body,
  Controller,
  Get,
  Param,
  Put,
  UseGuards,
} from '@nestjs/common';

import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import { CurrentUser } from '../../identity/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../../identity/interfaces';

import {
  LearningService,
  LearningSessionService,
} from '../services';
import { UpdateLearningStateDto } from '../dto/update-learning-state.dto';

@Controller('learning')
@UseGuards(JwtAuthGuard)
export class LearningController {
  constructor(
    private readonly service: LearningService,
    private readonly sessionService: LearningSessionService,
  ) {}

  @Get('me')
  async getMe(
    @CurrentUser()
    user: AuthenticatedUser,
  ) {
    return this.service.getMe(user.id);
  }

@Get('current-lesson')
async getCurrentLesson(
  @CurrentUser()
  user: AuthenticatedUser,
) {
  return this.service.getCurrentLesson(
    user.id,
  );
}

  @Put('me')
  async update(
    @CurrentUser()
    user: AuthenticatedUser,

    @Body()
    dto: UpdateLearningStateDto,
  ) {
    return this.service.update(
      user.id,
      dto,
    );
  }

 @Get('session/:lessonId')
async getSession(
  @Param('lessonId')
  lessonId: string,
) {
  console.log('========================');
  console.log('LEARNING SESSION');
  console.log('Lesson:', lessonId);
  console.log('========================');

  return this.sessionService.getSession(
    lessonId,
  );
}
}