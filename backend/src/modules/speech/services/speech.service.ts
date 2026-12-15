import {
  BadRequestException,
  Injectable,
  InternalServerErrorException,
} from '@nestjs/common';

import * as fs from 'node:fs/promises';
import * as path from 'node:path';

import { toFile } from 'openai';

import { openai } from '../openai.client';
import { SpeechResponse } from '../responses';

@Injectable()
export class SpeechService {
  async transcribe(
    file?: Express.Multer.File,
  ): Promise<SpeechResponse> {
    if (!file) {
      throw new BadRequestException(
        'Audio file is required.',
      );
    }

    try {
      console.log('==========================');
      console.log('OPENAI TRANSCRIPTION');
      console.log('==========================');

      console.log('Original Name:', file.originalname);
      console.log('Mime Type:', file.mimetype);
      console.log('Size:', file.size);
      console.log('Buffer Length:', file.buffer.length);

      const debugFile = path.join(
        process.cwd(),
        'speech-debug.wav',
      );

      await fs.writeFile(
        debugFile,
        file.buffer,
      );

      console.log('Saved debug file:', debugFile);

      const audioFile = await toFile(
        file.buffer,
        file.originalname || 'audio.wav',
        {
          type: file.mimetype,
        },
      );

      const transcription =
        await openai.audio.transcriptions.create({
          file: audioFile,
          model: 'whisper-1',
        });

      console.log('Whisper Result:', transcription.text);

      return new SpeechResponse(
        transcription.text,
        1.0,
        0,
      );
    } catch (error) {
      console.error(error);

      throw new InternalServerErrorException(
        'Speech transcription failed.',
      );
    }
  }
}