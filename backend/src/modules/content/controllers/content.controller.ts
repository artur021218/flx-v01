import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
} from '@nestjs/common';

import { ContentService } from '../services';

import {
  CreateDialogueDto,
  CreateDialogueLineDto,
  CreateVocabularyDto,
  UpdateVocabularyDto,
  CreateGrammarRuleDto,
  UpdateGrammarRuleDto,

} from '../dto';

import {
  CreateExerciseDto,
  UpdateExerciseDto,
  CreateExerciseOptionDto,
   CreateAssessmentDto,
  UpdateAssessmentDto,
} from '../dto';

@Controller()
export class ContentController {
  constructor(
    private readonly contentService: ContentService,
  ) {}

  // --------------------------------------------------
  // Lesson Content
  // --------------------------------------------------

  @Get('lessons/:id/content')
  async findLessonContent(
    @Param('id') id: string,
  ) {
    return this.contentService.findLessonContent(id);
  }

  // --------------------------------------------------
  // Dialogues
  // --------------------------------------------------

  @Get('dialogues/:id')
  async findDialogue(
    @Param('id') id: string,
  ) {
    return this.contentService.findDialogue(id);
  }

  @Post('lessons/:lessonId/dialogues')
  async createDialogue(
    @Param('lessonId') lessonId: string,
    @Body() dto: CreateDialogueDto,
  ) {
    return this.contentService.createDialogue({
      lessonId,
      ...dto,
    });
  }

  @Get('dialogues/:dialogueId/lines')
  async findDialogueLines(
    @Param('dialogueId') dialogueId: string,
  ) {
    return this.contentService.findDialogueLines(
      dialogueId,
    );
  }

  @Post('dialogues/:dialogueId/lines')
  async createDialogueLine(
    @Param('dialogueId') dialogueId: string,
    @Body() dto: CreateDialogueLineDto,
  ) {
    return this.contentService.createDialogueLine({
      dialogueId,
      ...dto,
    });
  }

  // --------------------------------------------------
  // Vocabulary
  // --------------------------------------------------

  @Post('lessons/:lessonId/vocabulary')
  async createVocabulary(
    @Param('lessonId') lessonId: string,
    @Body() dto: CreateVocabularyDto,
  ) {
    return this.contentService.createVocabulary({
      lessonId,
      ...dto,
    });
  }

  @Get('lessons/:lessonId/vocabulary')
  async findLessonVocabulary(
    @Param('lessonId') lessonId: string,
  ) {
    return this.contentService.findLessonVocabulary(
      lessonId,
    );
  }

  @Get('vocabulary/:id')
  async findVocabulary(
    @Param('id') id: string,
  ) {
    return this.contentService.findVocabulary(id);
  }

  @Patch('vocabulary/:id')
  async updateVocabulary(
    @Param('id') id: string,
    @Body() dto: UpdateVocabularyDto,
  ) {
    return this.contentService.updateVocabulary(
      id,
      dto,
    );
  }

  @Delete('vocabulary/:id')
  async deleteVocabulary(
    @Param('id') id: string,
  ) {
    return this.contentService.deleteVocabulary(id);
   }

// --------------------------------------------------
// Grammar
// --------------------------------------------------

@Post('lessons/:lessonId/grammar')
async createGrammarRule(
  @Param('lessonId') lessonId: string,
  @Body() dto: CreateGrammarRuleDto,
) {
  return this.contentService.createGrammarRule({
    lessonId,
    ...dto,
  });
}

@Get('lessons/:lessonId/grammar')
async findLessonGrammarRules(
  @Param('lessonId') lessonId: string,
) {
  return this.contentService.findLessonGrammarRules(
    lessonId,
  );
}

@Get('grammar/:id')
async findGrammarRule(
  @Param('id') id: string,
) {
  return this.contentService.findGrammarRule(id);
}

@Patch('grammar/:id')
async updateGrammarRule(
  @Param('id') id: string,
  @Body() dto: UpdateGrammarRuleDto,
) {
  return this.contentService.updateGrammarRule(
    id,
    dto,
  );
}

@Delete('grammar/:id')
async deleteGrammarRule(
  @Param('id') id: string,
) {
  return this.contentService.deleteGrammarRule(
    id,
  );
}

// -----------------------------
// Exercises
// -----------------------------

@Post('lessons/:lessonId/exercises')
createExercise(
  @Param('lessonId') lessonId: string,
  @Body() dto: CreateExerciseDto,
) {
  return this.contentService.createExercise(
    lessonId,
    dto,
  );
}

@Get('lessons/:lessonId/exercises')
findLessonExercises(
  @Param('lessonId') lessonId: string,
) {
  return this.contentService.findLessonExercises(
    lessonId,
  );
}

@Get('exercises/:id')
findExercise(
  @Param('id') id: string,
) {
  return this.contentService.findExercise(id);
}

@Patch('exercises/:id')
updateExercise(
  @Param('id') id: string,
  @Body() dto: UpdateExerciseDto,
) {
  return this.contentService.updateExercise(
    id,
    dto,
  );
}

@Delete('exercises/:id')
deleteExercise(
  @Param('id') id: string,
) {
  return this.contentService.deleteExercise(id);
}

// -----------------------------
// Exercise Options
// -----------------------------

@Post('exercises/:exerciseId/options')
createExerciseOption(
  @Param('exerciseId') exerciseId: string,
  @Body() dto: CreateExerciseOptionDto,
) {
  return this.contentService.createExerciseOption(
    exerciseId,
    dto,
  );
}

// -----------------------------
// Assessments
// -----------------------------

@Post('lessons/:lessonId/assessments')
createAssessment(
  @Param('lessonId') lessonId: string,
  @Body() dto: CreateAssessmentDto,
) {
  return this.contentService.createAssessment(
    lessonId,
    dto,
  );
}

@Get('lessons/:lessonId/assessments')
findLessonAssessments(
  @Param('lessonId') lessonId: string,
) {
  return this.contentService.findLessonAssessments(
    lessonId,
  );
}

@Get('assessments/:id')
findAssessment(
  @Param('id') id: string,
) {
  return this.contentService.findAssessment(id);
}

@Patch('assessments/:id')
updateAssessment(
  @Param('id') id: string,
  @Body() dto: UpdateAssessmentDto,
) {
  return this.contentService.updateAssessment(
    id,
    dto,
  );
}

@Delete('assessments/:id')
deleteAssessment(
  @Param('id') id: string,
) {
  return this.contentService.deleteAssessment(id);
}

@Get('exercises/:exerciseId/options')
findExerciseOptions(
  @Param('exerciseId') exerciseId: string,
) {
  return this.contentService.findExerciseOptions(
    exerciseId,
  );
}

}