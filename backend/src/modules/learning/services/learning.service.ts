import { ProfileRepository } from '../../profile/repositories';
import { CourseService } from '../../course/services';

import {
  Injectable,
  NotFoundException,
} from '@nestjs/common';

import { LearningRepository } from '../repositories';
import { LearningStateResponse } from '../responses/learning-state.response';
import { UpdateLearningStateDto } from '../dto/update-learning-state.dto';
import { ProgressionService } from './progression.service';

@Injectable()
export class LearningService {
  constructor(
    private readonly repository: LearningRepository,
    private readonly profileRepository: ProfileRepository,
    private readonly courseService: CourseService,
    private readonly progressionService: ProgressionService,
  ) {}

  async getMe(
    userId: string,
  ): Promise<LearningStateResponse> {
    const state =
      await this.repository.findByUserId(userId);

    if (!state) {
      throw new NotFoundException(
        'Learning state not found.',
      );
    }

    return new LearningStateResponse(state);
  }

  async update(
    userId: string,
    dto: UpdateLearningStateDto,
  ): Promise<LearningStateResponse> {
    // O avanço de posição NÃO é autoridade do cliente: currentUnitNumber/
    // currentLessonNumber são controlados pelo domínio de progressão.
    const state =
      await this.repository.update(
        userId,
        {
          ...(dto.xp !== undefined ? { xp: dto.xp } : {}),
          ...(dto.streak !== undefined ? { streak: dto.streak } : {}),
        },
      );

    return new LearningStateResponse(state);
  }

  async getCurrentLesson(userId: string) {
    const profile =
      await this.profileRepository.findByUserId(userId);

    if (!profile?.currentCourseId) {
      throw new NotFoundException(
        'Current course not defined.',
      );
    }

    const state =
      await this.repository.findByUserId(userId);

    if (!state) {
      throw new NotFoundException(
        'Learning state not found.',
      );
    }

    const lesson =
      await this.courseService.findLessonByPosition(
        profile.currentCourseId,
        state.currentUnitNumber,
        state.currentLessonNumber,
      );

    if (!lesson) {
      return {
        lessonId: null,
        title: null,
        unitNumber: null,
        lessonNumber: null,
        courseCode: null,
        state: 'COURSE_COMPLETED',
        journeyCompleted: true,
        totalRequiredActivities: 0,
        remainingRequiredActivities: 0,
      };
    }

    const journey =
      await this.progressionService.getLessonJourneyState(
        userId,
        lesson.id,
      );
    const journeyCompleted =
      await this.progressionService.isCourseCompleted(
        userId,
        lesson.unit.course.id,
      );

    return {
      lessonId: lesson.id,
      title: lesson.title,
      unitNumber: lesson.unit.number,
      lessonNumber: lesson.number,
      courseCode: lesson.unit.course.code,
      state: journeyCompleted ? 'COURSE_COMPLETED' : journey.state,
      journeyCompleted,
      totalRequiredActivities: journey.totalRequiredActivities,
      remainingRequiredActivities: journey.remainingRequiredActivities,
    };
  }
}