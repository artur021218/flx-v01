import { Controller, Get, Post, Param, Body, UseGuards, Request } from '@nestjs/common';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import type { AuthenticatedRequest } from '../../identity/interfaces';
import { ActivitySessionService } from '../services/activity-session.service';
import { CreateForLessonDto } from '../dto/create-for-lesson.dto';

@Controller('activity-session')
@UseGuards(JwtAuthGuard)
export class ActivitySessionController {
  constructor(private readonly sessionService: ActivitySessionService) {}

  @Post()
  create(@Request() req: AuthenticatedRequest, @Body() body: { activityId: string }) {
    return this.sessionService.create(req.user.id, body.activityId);
  }

  /**
   * Cria uma sessão para a próxima Activity required da Lesson.
   * Definido ANTES de `@Post(':id')` para evitar captura de rota.
   */
  @Post('for-lesson')
  createForLesson(
    @Request() req: AuthenticatedRequest,
    @Body() body: CreateForLessonDto,
  ) {
    return this.sessionService.createForLesson(req.user.id, body.lessonId);
  }

  /**
   * Resume discovery (READ-ONLY, autenticado).
   * Retorna a execução retomável mais recente do usuário (RuntimeState com
   * status ACTIVE ou IN_PROGRESS), ou hasActiveSession:false quando não houver
   * (incluindo execuções concluídas). Derivado exclusivamente do JWT.
   */
  @Get('resume')
  getResume(@Request() req: AuthenticatedRequest) {
    return this.sessionService.getResume(req.user.id);
  }

  @Post(':id')
  getSession(@Param('id') id: string) {
    return this.sessionService.getSession(id);
  }
}