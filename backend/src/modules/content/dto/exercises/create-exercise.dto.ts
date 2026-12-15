import { IsInt, IsOptional, IsString, Min } from 'class-validator';

export class CreateExerciseDto {
  @IsString()
  type: string;

  @IsString()
  question: string;

  @IsOptional()
  @IsString()
  instruction?: string;

  @IsOptional()
  @IsInt()
  @Min(0)
  order?: number;

  @IsOptional()
  @IsInt()
  @Min(1)
  difficulty?: number;
}