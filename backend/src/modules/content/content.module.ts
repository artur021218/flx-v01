import { Module } from '@nestjs/common';

import { LessonContentAssembler } from './assemblers';
import { ContentController } from './controllers';
import { ContentRepository } from './repositories';
import { ContentService } from './services';

@Module({
  controllers: [
    ContentController,
  ],

  providers: [
    ContentRepository,
    ContentService,
    LessonContentAssembler,
  ],

  exports: [
    ContentService,
    LessonContentAssembler,
  ],
})
export class ContentModule {}