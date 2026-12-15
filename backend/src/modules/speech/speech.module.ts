import { Module } from '@nestjs/common';

import { SpeechController } from './controllers';
import { SpeechService } from './services';

@Module({
  controllers: [
    SpeechController,
  ],

  providers: [
    SpeechService,
  ],

  exports: [
    SpeechService,
  ],
})
export class SpeechModule {}