export class LearningStepResponse {
  id: string;

  order: number;

  type: string;

  title: string;

  payload: unknown;
}

export class LearningSessionResponse {
  lessonId: string;

  title: string;

  description?: string;

  estimatedMinutes: number;

  steps: LearningStepResponse[];
}