import {
  Injectable,
  NotFoundException,
} from '@nestjs/common';

import { LessonStatus } from '@prisma/client';

import {
  LearningProgressRepository,
} from '../repositories';

import {
  LearningProgressResponse,
} from '../responses/learning-progress.response';

import {
  UpdateLearningProgressDto,
} from '../dto/update-learning-progress.dto';

import { ProgressionService } from './progression.service';

@Injectable()
export class LearningProgressService {
  constructor(
    private readonly repository: LearningProgressRepository,
    private readonly progressionService: ProgressionService,
  ) {}

  async getProgress(
    userId: string,
    lessonId: string,
  ): Promise<LearningProgressResponse> {
    const progress =
      await this.repository.findOrCreate(
        userId,
        lessonId,
      );

    return new LearningProgressResponse(progress);
  }

  async startLesson(
    userId: string,
    lessonId: string,
  ): Promise<LearningProgressResponse> {
    const progress =
      await this.repository.findOrCreate(
        userId,
        lessonId,
      );

    if (progress.status === LessonStatus.NOT_STARTED) {
      const updated =
        await this.repository.update(
          userId,
          lessonId,
          {
            status: LessonStatus.IN_PROGRESS,
            startedAt: new Date(),
          },
        );

      return new LearningProgressResponse(updated);
    }

    return new LearningProgressResponse(progress);
  }

  async updateProgress(
    userId: string,
    lessonId: string,
    dto: UpdateLearningProgressDto,
  ): Promise<LearningProgressResponse> {
    const existing =
      await this.repository.findByUserAndLesson(
        userId,
        lessonId,
      );

    if (!existing) {
      throw new NotFoundException(
        'Lesson progress not found.',
      );
    }

    const updated =
      await this.repository.update(
        userId,
        lessonId,
        dto,
      );

    return new LearningProgressResponse(updated);
  }

  async completeLesson(
    userId: string,
    lessonId: string,
  ): Promise<LearningProgressResponse> {
    // Conclusão por critério: obrigatórias da Lesson completas. Nunca conclui
    // Lesson CONTENT_PENDING (409) nem ignora Activities pendentes.
    await this.progressionService.completeLessonByCriteria(
      userId,
      lessonId,
    );

    const progress =
      await this.repository.findByUserAndLesson(
        userId,
        lessonId,
      );

    return new LearningProgressResponse(
      progress ??
        (await this.repository.findOrCreate(
          userId,
          lessonId,
        )),
    );
  }
}