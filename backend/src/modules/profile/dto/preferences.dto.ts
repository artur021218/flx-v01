import { IsBoolean, IsString, IsNumber, IsOptional, IsIn, Min, Max } from 'class-validator';

export class UpdatePreferencesDto {
  @IsOptional()
  @IsBoolean()
  notificationsEnabled?: boolean;

  @IsOptional()
  @IsString()
  @IsIn(['light', 'dark', 'system'])
  theme?: string;

  @IsOptional()
  @IsNumber()
  @Min(0.5)
  @Max(3.0)
  voiceSpeed?: number;

  @IsOptional()
  @IsBoolean()
  microphoneEnabled?: boolean;

  @IsOptional()
  @IsBoolean()
  speakerEnabled?: boolean;
}