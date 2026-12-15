import { Injectable } from '@nestjs/common';

import { ContentService } from '../../content/services';
import { LearningSessionAssembler } from '../assemblers';
import { LearningSessionResponse } from '../responses/learning-session.response';

@Injectable()
export class LearningSessionService {
  constructor(
    private readonly contentService: ContentService,
    private readonly assembler: LearningSessionAssembler,
  ) {}

  async getSession(
    lessonId: string,
  ): Promise<LearningSessionResponse> {
    const content =
      await this.contentService.findLessonContent(
        lessonId,
      );

    return this.assembler.assemble(content);
  }
}