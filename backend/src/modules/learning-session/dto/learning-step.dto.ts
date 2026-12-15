export type LearningStepType =
  | 'dialogue'
  | 'vocabulary'
  | 'grammar'
  | 'exercise'
  | 'assessment';

export class LearningStepDto {
  id: string;

  order: number;

  type: LearningStepType;

  title: string;

  payload: unknown;
}