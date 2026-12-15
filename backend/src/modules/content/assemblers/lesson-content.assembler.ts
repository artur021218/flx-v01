import { Injectable } from '@nestjs/common';

import { LessonContentResponse } from '../responses/lesson-content.response';

@Injectable()
export class LessonContentAssembler {
  assemble(data: any): LessonContentResponse {
    const response = new LessonContentResponse();

    response.lesson = {
      id: data.id,
      title: data.title,
      description: data.description,
      order: data.order,
    };

    response.dialogues = data.dialogues ?? [];

    response.vocabulary = data.vocabulary ?? [];

    response.grammar = data.grammar ?? [];

    response.exercises = data.exercises ?? [];

    response.assessments = data.assessments ?? [];

    return response;
  }
}