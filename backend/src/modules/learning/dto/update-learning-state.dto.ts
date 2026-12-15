import { IsInt, IsOptional, Min } from 'class-validator';

/**
 * Atualização de LearningState permitida ao cliente.
 *
 * currentUnitNumber / currentLessonNumber / completedLessons NÃO são
 * atualizáveis por quem consome a API: a posição da jornada é autoridade
 * do domínio de progressão (ProgressionService).
 */
export class UpdateLearningStateDto {
  @IsOptional()
  @IsInt()
  @Min(0)
  xp?: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  streak?: number;
}