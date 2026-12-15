import { Injectable } from '@nestjs/common';

import {
  LearningSessionResponse,
  LearningStepResponse,
} from '../responses/learning-session.response';

@Injectable()
export class LearningSessionAssembler {
  assemble(content: any): LearningSessionResponse {
    const response = new LearningSessionResponse();

    response.lessonId = content.id;
    response.title = content.title;
    response.description = content.description;
    response.estimatedMinutes =
      content.estimatedMinutes ?? 10;

    response.steps = [];

    let order = 1;

    if (content.dialogues?.length) {
      response.steps.push(
        this.createStep(
          order++,
          'dialogue',
          'Dialogue',
          content.dialogues,
        ),
      );
    }

    if (content.vocabulary?.length) {
      response.steps.push(
        this.createStep(
          order++,
          'vocabulary',
          'Vocabulary',
          content.vocabulary,
        ),
      );
    }

    if (content.grammars?.length) {
      response.steps.push(
        this.createStep(
          order++,
          'grammar',
          'Grammar',
          content.grammars,
        ),
      );
    }

    if (content.exercises?.length) {
      response.steps.push(
        this.createStep(
          order++,
          'exercise',
          'Exercises',
          content.exercises,
        ),
      );
    }

    if (content.assessments?.length) {
      response.steps.push(
        this.createStep(
          order++,
          'assessment',
          'Assessment',
          content.assessments,
        ),
      );
    }

    return response;
  }

  private createStep(
    order: number,
    type: string,
    title: string,
    payload: unknown,
  ): LearningStepResponse {
    const step = new LearningStepResponse();

    step.id = `${type}-${order}`;
    step.order = order;
    step.type = type;
    step.title = title;
    step.payload = payload;

    return step;
  }
}