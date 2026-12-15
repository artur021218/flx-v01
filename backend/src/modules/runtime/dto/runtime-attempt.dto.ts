import { IsString, IsInt, IsOptional, IsNumber, Min, IsDateString } from 'class-validator';

export class CreateAttemptDto {
  @IsString()
  sessionId!: string;

  @IsString()
  topicId!: string;

  @IsString()
  transcript!: string;

  @IsInt()
  @Min(0)
  durationMs!: number;

  @IsNumber()
  @IsOptional()
  confidence?: number;

  /**
   * Início da gravação (wall-clock). Opcional (fallback backend:
   * createdAt - durationMs). Não é obrigatório para a 1ª implementação.
   */
  @IsDateString()
  @IsOptional()
  startedAt?: string;
}