import { Controller, Get, UseGuards, Request } from '@nestjs/common';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import type { AuthenticatedRequest } from '../../identity/interfaces';
import { RecommendationService } from '../services/recommendation.service';

@Controller('recommendation')
@UseGuards(JwtAuthGuard)
export class RecommendationController {
  constructor(private readonly recommendationService: RecommendationService) {}

  @Get('current')
  getCurrent(@Request() req: AuthenticatedRequest) {
    return this.recommendationService.getCurrent(req.user.id);
  }
}