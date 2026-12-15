import { IsNotEmpty, IsString } from 'class-validator';

export class CreateForLessonDto {
  @IsString()
  @IsNotEmpty()
  lessonId!: string;
}