import { IsString, IsOptional, IsIn } from 'class-validator';

export class UpdateLearningProfileDto {
  @IsOptional()
  @IsString()
  @IsIn(['visual', 'auditory', 'reading', 'kinesthetic', 'conversation'])
  learningStyle?: string;

  @IsOptional()
  @IsString()
  @IsIn(['passive', 'active', 'balanced', 'immersive'])
  interactionStyle?: string;

  @IsOptional()
  @IsString()
  @IsIn(['easy', 'balanced', 'hard'])
  difficultyPreference?: string;

  @IsOptional()
  @IsString()
  @IsIn(['immediate', 'detailed', 'encouraging', 'direct'])
  feedbackStyle?: string;

  @IsOptional()
  @IsString()
  @IsIn(['chat', 'audio', 'visual', 'all'])
  communicationStyle?: string;
}