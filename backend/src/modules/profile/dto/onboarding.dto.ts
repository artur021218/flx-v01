import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  Matches,
  IsIn,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Max,
  Min,
} from 'class-validator';

export class StartOnboardingDto {
  @IsString()
  nativeLanguage!: string;  @IsOptional()
  @IsString()
  nativeVariant?: string;
  @IsOptional()
  @IsString()
  targetVariant?: string;

  @IsString()
  targetLanguage!: string;

  @IsString()
  @IsIn(['travel', 'conversation', 'business', 'exam', 'culture'])
  goal!: string;

  @IsInt()
  @Min(5)
  @Max(180)
  dailyMinutes!: number;

  @IsString()
  timezone!: string;

  @IsOptional()
  @IsString()
  country?: string;
}

export class UpdateOnboardingDto {
  @IsString()
  @IsNotEmpty()
  nativeLanguage!: string;  @IsOptional()
  @IsString()
  nativeVariant?: string;
  @IsOptional()
  @IsString()
  targetVariant?: string;

  @IsString()
  @IsNotEmpty()
  targetLanguage!: string;

  @IsString()
  @IsIn(['travel', 'conversation', 'business', 'exam', 'culture'])
  goal!: string;

  @IsInt()
  @Min(5)
  @Max(180)
  dailyMinutes!: number;

  @IsOptional()
  @IsString()
  timezone?: string;

  @IsOptional()
  @IsString()
  country?: string;

  @IsString()
  @IsNotEmpty()
  proficiencyLevel!: string;

  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(3)
  @IsString({ each: true })
  interests!: string[];

  @IsString()
  @IsNotEmpty()
  avatarUrl!: string;

  @Matches(/^#[0-9A-Fa-f]{8}$/)
  avatarBackgroundColor!: string;
}
