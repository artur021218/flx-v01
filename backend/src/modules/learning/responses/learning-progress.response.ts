import { LessonStatus } from '@prisma/client';

export class LearningProgressResponse {
  id: string;

  userId: string;

  lessonId: string;

  status: LessonStatus;

  progress: number;

  currentDialogue?: number;

  currentExercise?: number;

  startedAt?: Date;

  completedAt?: Date;

  createdAt: Date;

  updatedAt: Date;

  constructor(progress: {
    id: string;
    userId: string;
    lessonId: string;
    status: LessonStatus;
    progress: number;
    currentDialogue: number | null;
    currentExercise: number | null;
    startedAt: Date | null;
    completedAt: Date | null;
    createdAt: Date;
    updatedAt: Date;
  }) {
    this.id = progress.id;
    this.userId = progress.userId;
    this.lessonId = progress.lessonId;
    this.status = progress.status;
    this.progress = progress.progress;

    this.currentDialogue =
      progress.currentDialogue ?? undefined;

    this.currentExercise =
      progress.currentExercise ?? undefined;

    this.startedAt =
      progress.startedAt ?? undefined;

    this.completedAt =
      progress.completedAt ?? undefined;

    this.createdAt = progress.createdAt;
    this.updatedAt = progress.updatedAt;
  }
}