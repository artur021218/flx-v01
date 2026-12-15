import { Injectable } from '@nestjs/common';

import { ContentRepository } from '../repositories';

import {
  CreateDialogueDto,
  CreateDialogueLineDto,
  CreateVocabularyDto,
  UpdateVocabularyDto,
  CreateGrammarRuleDto,
  UpdateGrammarRuleDto,
  CreateAssessmentDto,
  UpdateAssessmentDto,
} from '../dto';

import {
  CreateExerciseDto,
  UpdateExerciseDto,
  CreateExerciseOptionDto,

} from '../dto';

@Injectable()
export class ContentService {
  constructor(
    private readonly repository: ContentRepository,
  ) {}

  async findLessonContent(id: string) {
    const content =
      await this.repository.findLessonContent(id);

    //console.log('LESSON CONTENT:', content);

    return content;
  }

  // -----------------------------
  // Dialogues
  // -----------------------------

  async createDialogue(
    data: CreateDialogueDto & {
      lessonId: string;
    },
  ) {
    return this.repository.createDialogue(data);
  }

  async findDialogue(id: string) {
    return this.repository.findDialogue(id);
  }

  async createDialogueLine(
    data: CreateDialogueLineDto & {
      dialogueId: string;
    },
  ) {
    return this.repository.createDialogueLine(data);
  }

  async findDialogueLines(dialogueId: string) {
    return this.repository.findDialogueLines(
      dialogueId,
    );
  }

  // -----------------------------
  // Vocabulary
  // -----------------------------

  async createVocabulary(
    data: CreateVocabularyDto & {
      lessonId: string;
    },
  ) {
    return this.repository.createVocabulary(data);
  }

 async findVocabulary(id: string) {
  const vocabulary =
    await this.repository.findVocabulary(id);

  //console.log('========================');
  //console.log('ID:', id);
  //console.log('RESULT:', vocabulary);
  //console.log('========================');

  return vocabulary;
}
  async findLessonVocabulary(lessonId: string) {
    return this.repository.findLessonVocabulary(
      lessonId,
    );
  }

  async updateVocabulary(
    id: string,
    data: UpdateVocabularyDto,
  ) {
    return this.repository.updateVocabulary(
      id,
      data,
    );
  }

  async deleteVocabulary(id: string) {
    return this.repository.deleteVocabulary(id);
  }

// -----------------------------
// Grammar
// -----------------------------

async createGrammarRule(
  data: CreateGrammarRuleDto & {
    lessonId: string;
  },
) {
  return this.repository.createGrammarRule(
    data,
  );
}

async findGrammarRule(id: string) {
  return this.repository.findGrammarRule(id);
}

async findLessonGrammarRules(
  lessonId: string,
) {
  return this.repository.findLessonGrammarRules(
    lessonId,
  );
}

async updateGrammarRule(
  id: string,
  data: UpdateGrammarRuleDto,
) {
  return this.repository.updateGrammarRule(
    id,
    data,
  );
}

async deleteGrammarRule(id: string) {
  return this.repository.deleteGrammarRule(
    id,
  );
}

async createExercise(
  lessonId: string,
  dto: CreateExerciseDto,
) {
  return this.repository.createExercise(
    lessonId,
    dto,
  );
}

async findExercise(id: string) {
  return this.repository.findExercise(id);
}

async findLessonExercises(
  lessonId: string,
) {
  return this.repository.findLessonExercises(
    lessonId,
  );
}

async updateExercise(
  id: string,
  dto: UpdateExerciseDto,
) {
  return this.repository.updateExercise(
    id,
    dto,
  );
}

async deleteExercise(id: string) {
  return this.repository.deleteExercise(id);
}

// -----------------------------
// Exercise Options
// -----------------------------

async createExerciseOption(
  exerciseId: string,
  dto: CreateExerciseOptionDto,
) {
  return this.repository.createExerciseOption(
    exerciseId,
    dto,
  );
}

async findExerciseOptions(
  exerciseId: string,
) {
  return this.repository.findExerciseOptions(
    exerciseId,
  );
}

// -----------------------------
// Assessments
// -----------------------------

async createAssessment(
  lessonId: string,
  dto: CreateAssessmentDto,
) {
  return this.repository.createAssessment(
    lessonId,
    dto,
  );
}

async findAssessment(id: string) {
  return this.repository.findAssessment(id);
}

async findLessonAssessments(
  lessonId: string,
) {
  return this.repository.findLessonAssessments(
    lessonId,
  );
}

async updateAssessment(
  id: string,
  dto: UpdateAssessmentDto,
) {
  return this.repository.updateAssessment(
    id,
    dto,
  );
}

async deleteAssessment(id: string) {
  return this.repository.deleteAssessment(id);
}

}