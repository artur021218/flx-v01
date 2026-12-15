import { Controller, Get, Post, Param, Body, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import { RuntimeService } from '../services/runtime.service';
import { CreateAttemptDto } from '../dto/runtime-attempt.dto';

@Controller('runtime')
@UseGuards(JwtAuthGuard)
export class RuntimeController {
  constructor(private readonly runtimeService: RuntimeService) {}

  @Get('lessons/:lessonId')
  getLessonRuntime(@Param('lessonId') lessonId: string) {
    return this.runtimeService.getLessonRuntime(lessonId);
  }

  @Get(':sessionId')
  getSessionRuntime(@Param('sessionId') sessionId: string) {
    return this.runtimeService.getSessionRuntime(sessionId);
  }

  // Compatibility route for existing clients.
  @Post('attempt')
  saveAttemptLegacy(@Body() dto: CreateAttemptDto) {
    return this.runtimeService.saveAttempt(dto);
  }

  @Post(':sessionId/attempt')
  saveAttempt(
    @Param('sessionId') sessionId: string,
    @Body() dto: CreateAttemptDto,
  ) {
    return this.runtimeService.saveAttempt({ ...dto, sessionId });
  }

  @Post(':sessionId/finish')
  finishSession(@Param('sessionId') sessionId: string) {
    return this.runtimeService.finishSession(sessionId);
  }

  @Post(':sessionId/topic')
  advanceTopic(@Param('sessionId') sessionId: string) {
    return this.runtimeService.getSessionRuntime(sessionId);
  }
}