import { Module } from '@nestjs/common';

import { CourseController } from './controllers';
import { CourseRepository } from './repositories';
import { CourseService } from './services';

@Module({
  controllers: [CourseController],

  providers: [
    CourseRepository,
    CourseService,
  ],

  exports: [
    CourseService,
    CourseRepository,
  ],
})
export class CourseModule {}