export class LearningStateResponse {
  id: string;
  userId: string;

currentUnitNumber: number;

currentLessonNumber: number;

  xp: number;
  streak: number;
  completedLessons: number;
  lastLessonAt?: Date;
  createdAt: Date;
  updatedAt: Date;

  constructor(state: {
    id: string;
    userId: string;
   currentUnitNumber: number;

currentLessonNumber: number;
    xp: number;
    streak: number;
    completedLessons: number;
    lastLessonAt: Date | null;
    createdAt: Date;
    updatedAt: Date;
  }) {
    this.id = state.id;
    this.userId = state.userId;
this.currentUnitNumber =
    state.currentUnitNumber;

this.currentLessonNumber =
    state.currentLessonNumber;
    this.xp = state.xp;
    this.streak = state.streak;
    this.completedLessons = state.completedLessons;
    this.lastLessonAt = state.lastLessonAt ?? undefined;
    this.createdAt = state.createdAt;
    this.updatedAt = state.updatedAt;
  }
}