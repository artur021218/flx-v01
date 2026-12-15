import { Controller, Get, Param } from '@nestjs/common';

import { CourseService } from '../services';

@Controller()
export class CourseController {
  constructor(
    private readonly courseService: CourseService,
  ) {}

  @Get('courses')
  async findAll() {
    return this.courseService.findAll();
  }

  @Get('courses/:code')
  async findByCode(
    @Param('code') code: string,
  ) {
    return this.courseService.findByCode(code);
  }

  @Get('lessons/:id')
  async findLesson(
    @Param('id') id: string,
  ) {
    return this.courseService.findLesson(id);
  }
}