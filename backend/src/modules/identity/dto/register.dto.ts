import {
  IsDateString,
  IsEmail,
  IsIn,
  IsNotEmpty,
  IsOptional,
  IsString,
  MinLength,
  Validate,
} from 'class-validator';

import { IsValidBirthday } from '../validators/is-valid-birthday.validator';

export class RegisterDto {
  @IsEmail()
  email: string;

  @MinLength(8)
  password: string;

  @IsOptional()
  @IsString()
  firstName?: string;

  @IsOptional()
  @IsString()
  lastName?: string;

  /** Data de nascimento em ISO-8601 (YYYY-MM-DD). Idade válida: 5 a 99 anos. */
  @IsNotEmpty()
  @IsString()
  @IsDateString()
  @Validate(IsValidBirthday)
  birthday: string;

  /** Valores canônicos: male | female | other. */
  @IsNotEmpty()
  @IsString()
  @IsIn(['male', 'female', 'other'])
  gender: string;
}