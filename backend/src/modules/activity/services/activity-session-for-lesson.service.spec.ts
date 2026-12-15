import { HttpException } from '@nestjs/common';
import { ActivitySessionService } from './activity-session.service';

describe('ActivitySessionService.createForLesson (POST /activity-session/for-lesson)', () => {
  function setup(overrides: {
    lesson?: any;
    lessonFindUniqueResult?: any;
    progression?: Partial<{
      getNextAvailableActivity: jest.Mock;
      lessonHasContent: jest.Mock;
      isCourseCompleted: jest.Mock;
    }>;
    sessionCreate?: jest.Mock;
  }) {
    const sessionCreate =
      overrides.sessionCreate ??
      jest.fn().mockResolvedValue({
        id: 'session-1',
        userId: 'user-1',
        activityId: 'act-1',
      });

    const sessionRepo = { create: sessionCreate };

    const prisma = {
      lesson: {
        findUnique: jest.fn().mockResolvedValue(
          overrides.lessonFindUniqueResult !== undefined
            ? overrides.lessonFindUniqueResult
            : { id: 'lesson-1', unit: { courseId: 'course-1' } },
        ),
      },
    };

    const progression = {
      getNextAvailableActivity:
        overrides.progression?.getNextAvailableActivity ??
        jest.fn().mockResolvedValue(null),
      lessonHasContent:
        overrides.progression?.lessonHasContent ??
        jest.fn().mockResolvedValue(false),
      isCourseCompleted:
        overrides.progression?.isCourseCompleted ??
        jest.fn().mockResolvedValue(false),
    };

    const service = new ActivitySessionService(
      sessionRepo as any,
      {} as any,
      prisma as any,
      progression as any,
    );

    return { service, sessionCreate, prisma, progression };
  }

  it('cria sessão apenas com Activity da própria Lesson (nunca de outra)', async () => {
    const available = {
      id: 'act-1',
      title: 'Greetings Speaking Practice',
      estimatedMinutes: 10,
      description: null,
    };
    const { service, sessionCreate, prisma, progression } = setup({
      progression: {
        getNextAvailableActivity: jest.fn().mockResolvedValue(available),
        lessonHasContent: jest.fn().mockResolvedValue(true),
      },
    });

    const result = await service.createForLesson('user-1', 'lesson-1');

    // A seleção é delegada ao domínio, mas fica mensurável que o lessonId
    // é repassado e a Activity NÃO vem de cache/catálogo global.
    expect(progression.getNextAvailableActivity).toHaveBeenCalledWith(
      'user-1',
      'lesson-1',
    );
    expect(sessionCreate).toHaveBeenCalledWith({
      userId: 'user-1',
      activityId: 'act-1',
    });
    expect(result).toEqual({
      sessionId: 'session-1',
      activityId: 'act-1',
      lessonId: 'lesson-1',
      activityTitle: 'Greetings Speaking Practice',
    });
    expect(prisma.lesson.findUnique).toHaveBeenCalledWith({
      where: { id: 'lesson-1' },
      include: { unit: { select: { courseId: true } } },
    });
  });

  it('lessons sem conteúdo → 409 LESSON_CONTENT_PENDING', async () => {
    const { service } = setup({
      progression: {
        getNextAvailableActivity: jest.fn().mockResolvedValue(null),
        lessonHasContent: jest.fn().mockResolvedValue(false),
      },
    });

    await expect(service.createForLesson('user-1', 'lesson-1')).rejects.toMatchObject({
      status: 409,
      response: { code: 'LESSON_CONTENT_PENDING', lessonId: 'lesson-1' },
    });
  });

  it('lesson completa + course completo → 409 COURSE_COMPLETED', async () => {
    const { service } = setup({
      progression: {
        getNextAvailableActivity: jest.fn().mockResolvedValue(null),
        lessonHasContent: jest.fn().mockResolvedValue(true),
        isCourseCompleted: jest.fn().mockResolvedValue(true),
      },
    });

    await expect(service.createForLesson('user-1', 'lesson-1')).rejects.toMatchObject({
      status: 409,
      response: { code: 'COURSE_COMPLETED' },
    });
  });

  it('lesson completa + curso INCOMPLETO → 409 LESSON_CONTENT_PENDING (sem silêncio)', async () => {
    const { service } = setup({
      progression: {
        getNextAvailableActivity: jest.fn().mockResolvedValue(null),
        lessonHasContent: jest.fn().mockResolvedValue(true),
        isCourseCompleted: jest.fn().mockResolvedValue(false),
      },
    });

    await expect(service.createForLesson('user-1', 'lesson-1')).rejects.toMatchObject({
      status: 409,
      response: { code: 'LESSON_CONTENT_PENDING' },
    });
  });

  it('lesson inexistente → 404', async () => {
    const { service } = setup({ lessonFindUniqueResult: null });

    await expect(service.createForLesson('user-1', 'missing')).rejects.toMatchObject({
      status: 404,
    });
  });
});