import { Injectable } from '@nestjs/common';

import { CourseRepository } from '../repositories';

@Injectable()
export class CourseService {
  constructor(
    private readonly repository: CourseRepository,
  ) {}

  async findAll() {
    return this.repository.findAll();
  }

  async findByCode(code: string) {
    return this.repository.findByCode(code);
  }

  async findLesson(id: string) {
    return this.repository.findLesson(id);
  }

async findLessonByPosition(
  courseId: string,
  unitNumber: number,
  lessonNumber: number,
) {
  return this.repository.findLessonByPosition(
    courseId,
    unitNumber,
    lessonNumber,
  );
}

}