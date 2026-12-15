import { Injectable } from '@nestjs/common';

import { PrismaService } from '../../../core/database/prisma';

@Injectable()
export class CourseRepository {
  constructor(
    private readonly prisma: PrismaService,
  ) {}

  async findAll() {
    return this.prisma.course.findMany({
      orderBy: {
        level: 'asc',
      },
      include: {
        units: {
          orderBy: {
            number: 'asc',
          },
        },
      },
    });
  }


  async findDefault() {
  return this.prisma.course.findFirst({
    where: {
      isDefault: true,
      isPublished: true,
    },
  });
}

 async findByCode(code: string) {
  return this.prisma.course.findUnique({
    where: {
      code,
    },
    include: {
      units: {
        orderBy: {
          number: 'asc',
        },
        include: {
          lessons: {
            orderBy: {
              number: 'asc',
            },
          },
        },
      },
    },
  });
}

  async findLesson(id: string) {
    return this.prisma.lesson.findUnique({
      where: {
        id,
      },
      include: {
        unit: {
          include: {
            course: true,
          },
        },
      },
    });
  }

async findLessonByPosition(
  courseId: string,
  unitNumber: number,
  lessonNumber: number,
) {
  return this.prisma.lesson.findFirst({
    where: {
      number: lessonNumber,

      unit: {
        number: unitNumber,
        courseId,
      },
    },

    include: {
      unit: {
        include: {
          course: true,
        },
      },
    },
  });
}

}