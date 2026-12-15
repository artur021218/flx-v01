import { PartialType } from '@nestjs/mapped-types';
import { CreateExerciseOptionDto } from './create-exercise-option.dto';

export class UpdateExerciseOptionDto extends PartialType(
  CreateExerciseOptionDto,
) {}