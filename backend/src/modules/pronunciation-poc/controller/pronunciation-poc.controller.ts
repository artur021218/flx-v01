import {
  Body,
  Controller,
  Get,
  Post,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';
import { PronunciationPocService } from '../service/pronunciation-poc.service';
import { PocAssessQueryDto } from '../dto/poc-assess.dto';

/**
 * POC isolado de Pronunciation Assessment — NÃO integra o Gold Path.
 *
 * Rotas:
 *   GET  /poc/pronunciation/engines  → engines disponíveis + configuradas
 *   GET  /poc/pronunciation/phrases  → frases controladas (Sports/Travel)
 *   POST /poc/pronunciation/assess   → áudio + referenceText → score normalizado
 */
@Controller('poc/pronunciation')
@UseGuards(JwtAuthGuard)
export class PronunciationPocController {
  constructor(private readonly service: PronunciationPocService) {}

  @Get('engines')
  listEngines() {
    return this.service.listEngines();
  }

  @Get('phrases')
  listPhrases() {
    return this.service.listPhrases();
  }

  @Post('assess')
  @UseInterceptors(FileInterceptor('audio'))
  assess(
    @Body() dto: PocAssessQueryDto,
    @UploadedFile() file: Express.Multer.File,
  ) {
    return this.service.assess({
      engine: dto.engine,
      phraseId: dto.phraseId,
      variant: dto.variant,
      file,
    });
  }
}
