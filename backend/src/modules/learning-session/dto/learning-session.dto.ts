import { LearningStepDto } from './learning-step.dto';

export class LearningSessionDto {
  id: string;

  lessonId: string;

  title: string;

  description?: string;

  estimatedMinutes: number;

  steps: LearningStepDto[];
}