import { Module } from '@nestjs/common';
import { ContentModule } from '../content/content.module';
import { LearningModule } from '../learning/learning.module';
import { RuntimeController } from './controllers/runtime.controller';
import { RuntimeService } from './services/runtime.service';
import { RuntimeRepository } from './repositories/runtime.repository';

@Module({
  imports: [ContentModule, LearningModule],
  controllers: [RuntimeController],
  providers: [RuntimeService, RuntimeRepository],
  exports: [RuntimeService],
})
export class RuntimeModule {}