import {
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsPositive,
  IsString,
} from 'class-validator';

import { DialogueScenario } from '@prisma/client';

export class CreateDialogueDto {
  @IsString()
  @IsNotEmpty()
  title!: string;

  @IsOptional()
  @IsString()
  description?: string;

  @IsOptional()
  @IsEnum(DialogueScenario)
  scenario?: DialogueScenario;

  @IsInt()
  @IsPositive()
  order!: number;

  @IsInt()
  @IsPositive()
  estimatedMinutes!: number;
}