import { LessonStatus } from '@prisma/client';
import { IsEnum, IsInt, IsOptional, Min } from 'class-validator';

export class UpdateLearningProgressDto {
  @IsOptional()
  @IsEnum(LessonStatus)
  status?: LessonStatus;

  @IsOptional()
  @IsInt()
  @Min(0)
  progress?: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  currentDialogue?: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  currentExercise?: number;
}