import {
  Controller,
  Get,
  Post,
  Param,
  Request,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import type { AuthenticatedRequest } from '../../identity/interfaces';
import { RuntimeAssessmentService } from '../services/assessment.service';
import { RecommendationService } from '../services/recommendation.service';

@Controller('assessment')
@UseGuards(JwtAuthGuard)
export class RuntimeAssessmentController {
  constructor(
    private readonly assessmentService: RuntimeAssessmentService,
    private readonly recommendationService: RecommendationService,
  ) {}

  @Get(':sessionId')
  getAssessment(@Param('sessionId') sessionId: string) {
    return this.assessmentService.getAssessment(sessionId);
  }

  @Post(':sessionId/generate')
  async generate(
    @Request() req: AuthenticatedRequest,
    @Param('sessionId') sessionId: string,
  ) {
    const assessment = await this.assessmentService.generate(sessionId);

    // Persiste/atualiza a Recommendation a partir do Assessment REAL desta
    // sessão (REINFORCE/CONTINUE/ADVANCE/START). Sem este passo a
    // fl_recommendation ficava congelada na última geração manual (estado
    // stale), fazendo o fluxo abrir uma atividade de um contexto anterior
    // (ex: Health) depois que os interesses mudaram para Sports.
    await this.recommendationService.generate(req.user.id, sessionId);

    return assessment;
  }
}
