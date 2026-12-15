import { IsIn, IsString, IsNotEmpty } from 'class-validator';

export class PocAssessQueryDto {
  @IsString()
  @IsNotEmpty()
  phraseId!: string;

  @IsIn(['en-US', 'en-GB'])
  variant!: 'en-US' | 'en-GB';

  @IsIn(['speechace', 'azure'])
  engine!: 'speechace' | 'azure';
}
