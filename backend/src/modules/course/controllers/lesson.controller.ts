import { Controller, Get, Param } from '@nestjs/common';

@Controller('lessons')
export class LessonController {
  @Get(':id')
  findById(@Param('id') id: string) {
    return {
      id,
    };
  }
}