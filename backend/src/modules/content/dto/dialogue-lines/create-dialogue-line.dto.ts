import {
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsPositive,
  IsString,
} from 'class-validator';

import { SpeakerRole } from '@prisma/client';

export class CreateDialogueLineDto {
  @IsEnum(SpeakerRole)
  speaker!: SpeakerRole;

  @IsString()
  @IsNotEmpty()
  text!: string;

  @IsOptional()
  @IsString()
  translation?: string;

  @IsInt()
  @IsPositive()
  order!: number;
}