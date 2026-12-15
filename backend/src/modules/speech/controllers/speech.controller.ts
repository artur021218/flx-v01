import {
  Controller,
  Post,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';

import { FileInterceptor } from '@nestjs/platform-express';

import { JwtAuthGuard } from '../../identity/guards/jwt-auth.guard';

import { SpeechService } from '../services';

@Controller('speech')
@UseGuards(JwtAuthGuard)
export class SpeechController {
  constructor(
    private readonly service: SpeechService,
  ) {}

 @Post('transcribe')
@UseInterceptors(FileInterceptor('audio'))
async transcribe(
  @UploadedFile()
  file: Express.Multer.File,
) {
  console.log('ENTROU NO CONTROLLER');

  return this.service.transcribe(file);
}
}