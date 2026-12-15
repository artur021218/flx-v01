import { Injectable } from '@nestjs/common';
import {
  DifficultyLevel,
  DialogueScenario,
  PartOfSpeech,
  SpeakerRole,
} from '@prisma/client';
import { PrismaService } from '../../../core/database/prisma';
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
  CreateExerciseOptionDto,
} from '../dto';

import {
  CreateExerciseDto,
  UpdateExerciseDto,
} from '../dto';

@Injectable()
export class ContentRepository {
  constructor(
    private readonly prisma: PrismaService,
  ) {}

  async findLessonContent(id: string) {
    try {
      console.log('========================================');
      console.log('ContentRepository.findLessonContent');
      console.log('LessonId:', id);
      console.log('========================================');

      const lesson = await this.prisma.lesson.findUnique({
        where: {
          id,
        },

        include: {
          dialogues: {
            orderBy: {
              order: 'asc',
            },
            include: {
              lines: {
                orderBy: {
                  order: 'asc',
                },
              },
            },
          },

          vocabulary: {
            orderBy: {
              order: 'asc',
            },
          },

          grammar: {
            orderBy: {
              order: 'asc',
            },
          },

          exercises: {
            orderBy: {
              order: 'asc',
            },
            include: {
              options: {
                orderBy: {
                  order: 'asc',
                },
              },
            },
          },

          unit: {
            include: {
              course: true,
            },
          },
        },
      });

      if (!lesson) {
        console.log('Lesson NOT FOUND');
      } else {
        console.log('Lesson FOUND');
        console.log('Title:', lesson.title);
        console.log('Dialogues:', lesson.dialogues.length);
        console.log('Vocabulary:', lesson.vocabulary.length);
        console.log('Grammar:', lesson.grammar.length);
        console.log('Exercises:', lesson.exercises.length);
        console.log('Unit:', lesson.unit?.title);
        console.log('Course:', lesson.unit?.course?.title);
      }

      return lesson;
    } catch (error: any) {
      console.error('========================================');
      console.error('PRISMA ERROR - findLessonContent');
      console.error('LessonId:', id);
      console.error('Message:', error?.message);
      console.error('Code:', error?.code);
      console.error('Meta:', error?.meta);
      console.error('Stack:', error?.stack);
      console.error('========================================');

      throw error;
    }
  }
  async createDialogue(data: {
    lessonId: string;
    title: string;
    description?: string;
    scenario?: DialogueScenario;
    order: number;
    estimatedMinutes?: number;
  }) {
    return this.prisma.dialogue.create({
      data: {
        lessonId: data.lessonId,
        title: data.title,
        description: data.description,
        scenario: data.scenario,
        order: data.order,
        estimatedMinutes: data.estimatedMinutes ?? 3,
      },
    });
  }

  async findDialogue(id: string) {
    return this.prisma.dialogue.findUnique({
      where: {
        id,
      },
      include: {
        lines: {
          orderBy: {
            order: 'asc',
          },
        },
      },
    });
  }
async createDialogueLine(data: {
  dialogueId: string;
  speaker: SpeakerRole;
  text: string;
  translation?: string;
  order: number;
}) {
  return this.prisma.dialogueLine.create({
    data: {
      dialogueId: data.dialogueId,
      speaker: data.speaker,
      text: data.text,
      translation: data.translation,
      order: data.order,
    },
  });
}

async findDialogueLines(dialogueId: string) {
  return this.prisma.dialogueLine.findMany({
    where: {
      dialogueId,
    },
    orderBy: {
      order: 'asc',
    },
  });
}

async createVocabulary(data: {
  lessonId: string;
  word: string;
  translation: string;
  phonetic?: string;
  partOfSpeech?: PartOfSpeech;
  difficulty?: DifficultyLevel;
  example?: string;
  order: number;
}) {
  return this.prisma.vocabulary.create({
    data: {
      lessonId: data.lessonId,
      word: data.word,
      translation: data.translation,
      phonetic: data.phonetic,
      partOfSpeech: data.partOfSpeech,
      difficulty: data.difficulty,
      example: data.example,
      order: data.order,
    },
  });
}

async findVocabulary(id: string) {
  return this.prisma.vocabulary.findUnique({
    where: {
      id,
    },
  });
}

async findLessonVocabulary(lessonId: string) {
  return this.prisma.vocabulary.findMany({
    where: {
      lessonId,
    },
    orderBy: {
      order: 'asc',
    },
  });
}

async updateVocabulary(
  id: string,
  data: {
    word?: string;
    translation?: string;
    phonetic?: string;
    partOfSpeech?: any;
    difficulty?: any;
    example?: string;
    order?: number;
  },
) {
  return this.prisma.vocabulary.update({
    where: {
      id,
    },
    data,
  });
}

async deleteVocabulary(id: string) {
  return this.prisma.vocabulary.delete({
    where: {
      id,
    },
  });
}

// -----------------------------
// Grammar
// -----------------------------

async createGrammarRule(
  data: CreateGrammarRuleDto & {
    lessonId: string;
  },
) {
  return this.prisma.grammarRule.create({
    data,
  });
}

async findGrammarRule(id: string) {
  return this.prisma.grammarRule.findUnique({
    where: {
      id,
    },
  });
}

async findLessonGrammarRules(
  lessonId: string,
) {
  return this.prisma.grammarRule.findMany({
    where: {
      lessonId,
    },
    orderBy: {
      order: 'asc',
    },
  });
}

async updateGrammarRule(
  id: string,
  data: UpdateGrammarRuleDto,
) {
  return this.prisma.grammarRule.update({
    where: {
      id,
    },
    data,
  });
}

async deleteGrammarRule(id: string) {
  await this.prisma.grammarRule.delete({
    where: {
      id,
    },
  });

  return {
    id,
    deleted: true,
  };
}

async createExercise(
  lessonId: string,
  dto: CreateExerciseDto,
) {
  return this.prisma.exercise.create({
    data: {
      lessonId,
      type: dto.type,
      question: dto.question,
      instruction: dto.instruction,
      order: dto.order ?? 0,
      difficulty: dto.difficulty ?? 1,
    },
  });
}

async findExercise(id: string) {
  return this.prisma.exercise.findUnique({
    where: { id },
  });
}

async findLessonExercises(lessonId: string) {
  return this.prisma.exercise.findMany({
    where: { lessonId },
    orderBy: {
      order: 'asc',
    },
  });
}

async updateExercise(
  id: string,
  dto: UpdateExerciseDto,
) {
  return this.prisma.exercise.update({
    where: { id },
    data: dto,
  });
}

async deleteExercise(id: string) {
  await this.prisma.exercise.delete({
    where: { id },
  });

  return {
    id,
    deleted: true,
  };
}

// -----------------------------
// Exercise Options
// -----------------------------

async createExerciseOption(
  exerciseId: string,
  dto: CreateExerciseOptionDto,
) {
  return this.prisma.exerciseOption.create({
    data: {
      exerciseId,
      text: dto.text,
      isCorrect: dto.isCorrect ?? false,
      order: dto.order,
    },
  });
}

async findExerciseOptions(
  exerciseId: string,
) {
  return this.prisma.exerciseOption.findMany({
    where: {
      exerciseId,
    },
    orderBy: {
      order: 'asc',
    },
  });
}

// -----------------------------
// Assessments
// -----------------------------

  async createAssessment(
    lessonId: string,
    dto: CreateAssessmentDto,
  ) {
    return this.prisma.lessonAssessment.create({
      data: {
        lessonId,
        title: dto.title,
      description: dto.description,
      passingScore: dto.passingScore ?? 70,
      maxAttempts: dto.maxAttempts ?? 3,
      timeLimitSeconds: dto.timeLimitSeconds,
      published: dto.published ?? false,
    } as any,
  });
}

async findAssessment(id: string) {
    return this.prisma.lessonAssessment.findUnique({
    where: { id },
  });
}

  async findLessonAssessments(
    lessonId: string,
  ) {
    return this.prisma.lessonAssessment.findMany({
      where: { lessonId },
    orderBy: {
      createdAt: 'asc',
    },
  });
}

async updateAssessment(
  id: string,
  dto: UpdateAssessmentDto,
) {
    return this.prisma.lessonAssessment.update({
    where: { id },
    data: dto as any,
  });
}

async deleteAssessment(id: string) {
  await this.prisma.lessonAssessment.delete({
    where: { id },
  });

  return {
    id,
    deleted: true,
  };
}


}