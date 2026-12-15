import { PartialType } from '@nestjs/mapped-types';

import { CreateGrammarRuleDto } from './create-grammar-rule.dto';

export class UpdateGrammarRuleDto extends PartialType(
  CreateGrammarRuleDto,
) {}