import {
  Body,
  Controller,
  Get,
  Post,
  Param,
  UseGuards,
  StreamableFile,
} from '@nestjs/common';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import { ImmersionService } from '../services/immersion.service';
import { TtsService } from '../services/tts.service';

/**
 * Immersion V1.2 — conversação contextual adaptativa (voz real mantida).
 *
 * - `POST /immersion/:sessionId`        — experiência (read-only): micro-história
 *   adaptativa + pergunta de ponte + fallbacks de encadeamento;
 * - `POST /immersion/:sessionId/turn`   — encadeamento: recebe a última resposta
 *   do aluno e devolve a PRÓXIMA pergunta (estateless, contexto + nível);
 * - `GET  /immersion/:sessionId/audio`  — MP3 da narração (TTS/cache), com
 *   velocidade reduzida em A1/A2.
 *
 * O fluxo Assessment #1 → Immersion → conversa → Assessment #2 permanece o
 * mesmo; a produção da conversa é consolidada e enviada aos endpoints
 * existentes de runtime/assessment.
 */
@Controller('immersion')
@UseGuards(JwtAuthGuard)
export class ImmersionController {
  constructor(
    private readonly immersionService: ImmersionService,
    private readonly ttsService: TtsService,
  ) {}

  @Post(':sessionId')
  getImmersion(@Param('sessionId') sessionId: string) {
    return this.immersionService.getForSession(sessionId);
  }

  @Post(':sessionId/turn')
  nextTurn(
    @Param('sessionId') sessionId: string,
    @Body() body: { text?: string; turn?: number },
  ) {
    const text = (body?.text ?? '').trim();
    return this.immersionService.getNextTurn(sessionId, text, body?.turn ?? 0);
  }

  @Get(':sessionId/audio')
  async getAudio(@Param('sessionId') sessionId: string) {
    const experience = await this.immersionService.getForSession(sessionId);
    // V1.2 — níveis iniciais: ~10% mais lento na experiência de áudio.
    const speed = ['A1', 'A2'].includes(experience.level) ? 0.9 : 1.0;
    const buffer = await this.ttsService.getAudio(
      sessionId,
      experience.narration,
      speed,
    );
    return new StreamableFile(buffer, {
      type: 'audio/mpeg',
      disposition: `inline; filename="immersion-${sessionId}.mp3"`,
    });
  }
}