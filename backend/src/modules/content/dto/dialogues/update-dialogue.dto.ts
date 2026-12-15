import { PartialType } from '@nestjs/mapped-types';
import { CreateDialogueDto } from './create-dialogue.dto';

export class UpdateDialogueDto extends PartialType(
  CreateDialogueDto,
) {}