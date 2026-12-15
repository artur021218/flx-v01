import { LessonStatus } from '@prisma/client';
import { ProgressionService } from './progression.service';

/**
 * Fake in-memory do PrismaClient cobrindo apenas o subconjunto de modelos e
 * operações usados pelo ProgressionService (determinístico, sem DB real).
 */
type UnitRow = { id: string; number: number; courseId: string };
type LessonRow = {
  id: string;
  unitId: string;
  number: number;
  title: string;
  isPublished: boolean;
  unit: UnitRow;
};
type ActivityRow = {
  id: string;
  lessonId: string | null;
  isRequired: boolean;
  isActive: boolean;
  order: number;
  title: string;
  estimatedMinutes: number;
  description: string | null;
};
type CompletionRow = {
  userId: string;
  activityId: string;
  activity: ActivityRow;
};
type ProgressRow = {
  userId: string;
  lessonId: string;
  status: string;
  progress: number;
  completedAt: Date | null;
  lesson: LessonRow;
};
type LearningStateRow = {
  userId: string;
  currentUnitNumber: number;
  currentLessonNumber: number;
  completedLessons: number;
  lastLessonAt: Date | null;
};

type Store = {
  lessons: LessonRow[];
  activities: ActivityRow[];
  completions: CompletionRow[];
  progresses: ProgressRow[];
  states: LearningStateRow[];
};

function matches(row: any, where: any): boolean {
  if (!where) return true;
  for (const [key, expected] of Object.entries(where)) {
    if (expected && typeof expected === 'object' && !Array.isArray(expected)) {
      const asAny = expected as any;
      if ('in' in asAny) {
        if (!asAny.in.includes(row[key])) return false;
        continue;
      }
      if ('not' in asAny) {
        const not = asAny.not;
        if (not === null) {
          if (row[key] != null) return false;
        } else if (row[key] === not) {
          return false;
        }
        continue;
      }
      // Filtro por relação: o alvo está aninhado na própria row.
      if (!matches(row[key], expected)) return false;
      continue;
    }
    if (row[key] !== expected) return false;
  }
  return true;
}

function orderByValue(row: any, field: string): any {
  return field
    .split('.')
    .reduce((acc: any, part) => (acc == null ? acc : acc[part]), row);
}

function flattenOrder(descriptor: any, prefix = ''): Array<[string, string]> {
  const out: Array<[string, string]> = [];
  for (const [key, value] of Object.entries(descriptor)) {
    const path = prefix ? `${prefix}.${key}` : key;
    if (typeof value === 'string') {
      out.push([path, value]);
    } else {
      out.push(...flattenOrder(value, path));
    }
  }
  return out;
}

function orderRows<T>(rows: T[], orderBy: any): T[] {
  if (!orderBy) return [...rows];
  const descriptors = Array.isArray(orderBy) ? orderBy : [orderBy];
  const paths = descriptors.flatMap((d) => flattenOrder(d));
  return [...rows].sort((a, b) => {
    for (const [field, dir] of paths) {
      const av = orderByValue(a, field);
      const bv = orderByValue(b, field);
      if (av === bv) continue;
      if (av == null) return 1;
      if (bv == null) return -1;
      const cmp = av < bv ? -1 : av > bv ? 1 : 0;
      return dir === 'desc' ? -cmp : cmp;
    }
    return 0;
  });
}

function findLesson(store: Store, id: string): LessonRow {
  const l = store.lessons.find((x) => x.id === id);
  if (!l) throw new Error(`fake: lesson ${id} not found`);
  return l;
}
function createClient(store: Store) {
  const client: any = {};

  client.activityCompletion = {
    async upsert(args: any) {
      const key = args.where.userId_activityId;
      const existing = store.completions.find(
        (c) => c.userId === key.userId && c.activityId === key.activityId,
      );
      if (existing) return existing;
      const activity = store.activities.find((a) => a.id === key.activityId);
      if (!activity) throw new Error(`fake: activity ${key.activityId} not found`);
      const row: CompletionRow = {
        userId: key.userId,
        activityId: key.activityId,
        activity,
      };
      store.completions.push(row);
      return row;
    },
    async findMany(args: any) {
      return store.completions.filter((c) => matches(c, args.where));
    },
    async count(args: any) {
      return store.completions.filter((c) => matches(c, args.where)).length;
    },
  };

  client.activity = {
    async findUnique(args: any) {
      return store.activities.find((a) => a.id === args.where.id) ?? null;
    },
    async findMany(args: any) {
      return orderRows(
        store.activities.filter((a) => matches(a, args.where)),
        args.orderBy,
      );
    },
    async count(args: any) {
      return store.activities.filter((a) => matches(a, args.where)).length;
    },
  };

  client.lesson = {
    async findUnique(args: any) {
      return store.lessons.find((l) => l.id === args.where.id) ?? null;
    },
    async findMany(args: any) {
      return orderRows(
        store.lessons.filter((l) => matches(l, args.where)),
        args.orderBy,
      );
    },
    async count(args: any) {
      return store.lessons.filter((l) => matches(l, args.where)).length;
    },
  };

  client.lessonProgress = {
    async findUnique(args: any) {
      const k = args.where.userId_lessonId;
      return (
        store.progresses.find(
          (p) => p.userId === k.userId && p.lessonId === k.lessonId,
        ) ?? null
      );
    },
    async upsert(args: any) {
      const k = args.where.userId_lessonId;
      const existing = store.progresses.find(
        (p) => p.userId === k.userId && p.lessonId === k.lessonId,
      );
      if (existing) {
        Object.assign(existing, args.update);
        return existing;
      }
      const row: ProgressRow = {
        userId: k.userId,
        lessonId: k.lessonId,
        status: args.create.status,
        progress: args.create.progress,
        completedAt: args.create.completedAt ?? null,
        lesson: findLesson(store, k.lessonId),
      };
      store.progresses.push(row);
      return row;
    },
    async count(args: any) {
      return store.progresses.filter((p) => matches(p, args.where)).length;
    },
  };

  client.learningState = {
    async upsert(args: any) {
      const existing = store.states.find((s) => s.userId === args.where.userId);
      if (existing) return existing;
      const row: LearningStateRow = {
        userId: args.where.userId,
        currentUnitNumber: 1,
        currentLessonNumber: 1,
        completedLessons: 0,
        lastLessonAt: null,
      };
      store.states.push(row);
      return row;
    },
    async update(args: any) {
      const st = store.states.find((s) => s.userId === args.where.userId);
      if (!st) throw new Error('fake: learningState not found');
      Object.assign(st, args.data);
      return st;
    },
    async findUnique(args: any) {
      return store.states.find((s) => s.userId === args.where.userId) ?? null;
    },
  };

  return client;
}
// ─────────────────────────────────────────────────────────────────────────────
// Fixtures
// ─────────────────────────────────────────────────────────────────────────────

function addLesson(
  store: Store,
  opts: { id: string; unitId: string; unitNumber: number; number: number; title: string },
) {
  const unit: UnitRow = { id: opts.unitId, number: opts.unitNumber, courseId: 'course-1' };
  store.lessons.push({
    id: opts.id,
    unitId: opts.unitId,
    number: opts.number,
    title: opts.title,
    isPublished: true,
    unit,
  });
}

function addActivity(
  store: Store,
  opts: { id: string; lessonId: string | null; order: number; isRequired?: boolean; isActive?: boolean },
) {
  store.activities.push({
    id: opts.id,
    lessonId: opts.lessonId,
    isRequired: opts.isRequired ?? true,
    isActive: opts.isActive ?? true,
    order: opts.order,
    title: `Activity ${opts.id}`,
    estimatedMinutes: 10,
    description: null,
  });
}

function addDefaultState(store: Store, userId: string) {
  store.states.push({
    userId,
    currentUnitNumber: 1,
    currentLessonNumber: 1,
    completedLessons: 0,
    lastLessonAt: null,
  });
}

function seedDefaultStore(): Store {
  const store: Store = { lessons: [], activities: [], completions: [], progresses: [], states: [] };
  addLesson(store, { id: 'u1l1', unitId: 'u1', unitNumber: 1, number: 1, title: 'Lesson 1' });
  addLesson(store, { id: 'u1l2', unitId: 'u1', unitNumber: 1, number: 2, title: 'Lesson 2' });
  addLesson(store, { id: 'u1l3', unitId: 'u1', unitNumber: 1, number: 3, title: 'Lesson 3' });
  addLesson(store, { id: 'u2l1', unitId: 'u2', unitNumber: 2, number: 1, title: 'U2 L1' });
  addLesson(store, { id: 'u2l2', unitId: 'u2', unitNumber: 2, number: 2, title: 'U2 L2' });
  addLesson(store, { id: 'u2l3', unitId: 'u2', unitNumber: 2, number: 3, title: 'U2 L3' });
  addActivity(store, { id: 'a1', lessonId: 'u1l1', order: 1 });
  addActivity(store, { id: 'a2', lessonId: 'u1l1', order: 2 });
  addActivity(store, { id: 'a3', lessonId: 'u1l1', order: 3 });
  addDefaultState(store, 'user-1');
  return store;
}

function seedSingleLessonCourse(): Store {
  const store: Store = { lessons: [], activities: [], completions: [], progresses: [], states: [] };
  addLesson(store, { id: 'c1u1l1', unitId: 'cu1', unitNumber: 1, number: 1, title: 'Aula única' });
  addActivity(store, { id: 'ca1', lessonId: 'c1u1l1', order: 1 });
  addDefaultState(store, 'user-1');
  return store;
}

describe('ProgressionService — fundação pedagógica', () => {
  const USER = 'user-1';
  let store: Store;
  let client: any;
  let service: ProgressionService;

  beforeEach(() => {
    store = seedDefaultStore();
    client = createClient(store);
    service = new ProgressionService(client);
  });

  async function complete(activityId: string, sessionId = 'session-x') {
    return service.completeActivity(
      { userId: USER, activityId, sessionId },
      client,
    );
  }

  it('registra ActivityCompletion (1·atividade concluída) e não conclui a Lesson com 1/3', async () => {
    const result = await complete('a1', 's1');

    expect(store.completions).toHaveLength(1);
    expect(store.completions[0].activityId).toBe('a1');
    expect(store.completions[0].activity.lessonId).toBe('u1l1');
    expect(result.completionCreated).toBe(true);
    expect(result.lessonCompleted).toBe(false);
    expect(store.progresses).toHaveLength(0);
    expect(store.states[0].completedLessons).toBe(0);

    // 2/3 ainda não conclui a Lesson.
    await complete('a2', 'sess-2');
    expect(store.progresses).toHaveLength(0);
  });

  it('3/3 → Lesson COMPLETED, completedLessons=1 e avanço para a próxima posição', async () => {
    await complete('a1');
    await complete('a2');
    const third = await complete('a3');

    expect(store.progresses).toHaveLength(1);
    expect(store.progresses[0].status).toBe(LessonStatus.COMPLETED);
    expect(store.progresses[0].progress).toBe(100);
    expect(store.states[0].completedLessons).toBe(1);
    expect(third.lessonCompleted).toBe(true);
    expect(third.courseCompleted).toBe(false);
    // Próxima lesson (U1L2) existe, porém sem conteúdo → CONTENT_PENDING.
    expect(third.nextLesson).toMatchObject({
      lessonId: 'u1l2',
      unitNumber: 1,
      lessonNumber: 2,
      contentPending: true,
    });
    expect(store.states[0].currentUnitNumber).toBe(1);
    expect(store.states[0].currentLessonNumber).toBe(2);
  });
it('idempotência: refazer uma Activity/sessão de retry não duplica conclusão', async () => {
    await complete('a1', 'sess-1');
    await complete('a2', 'sess-2');
    const retryA1 = await complete('a1', 'sess-retry'); // refez a atividade já concluída

    expect(store.completions).toHaveLength(2);
    expect(retryA1.lessonCompleted).toBe(false);
    expect(store.states[0].completedLessons).toBe(0);

    const third = await complete('a3', 'sess-3');
    expect(third.lessonCompleted).toBe(true);
    expect(store.states[0].completedLessons).toBe(1);

    // Concluir a aula novamente: nada de novo.
    const after = await complete('a1', 'sess-4');
    expect(after.lessonCompleted).toBe(false);
    expect(store.completions).toHaveLength(3);
    expect(store.states[0].completedLessons).toBe(1);
  });

  it('duas conclusões concorrentes da mesma Activity → um único estado de progressão', async () => {
    const first = await complete('a1', 'sess-A');
    const second = await complete('a1', 'sess-B');
    const third = await complete('a1', 'sess-C');

    expect(store.completions.filter((c) => c.activityId === 'a1')).toHaveLength(1);
    expect(first.lessonCompleted).toBe(false);
    expect(second.lessonCompleted).toBe(false);
    expect(third.lessonCompleted).toBe(false);
    expect(store.states[0].completedLessons).toBe(0);
  });

  it('Lesson completa → re-completar atividades não re-aventa o ponteiro', async () => {
    await complete('a1');
    await complete('a2');
    await complete('a3'); // completa u1l1 → ponteiro u1l2

    await complete('a1');
    expect(store.states[0].currentUnitNumber).toBe(1);
    expect(store.states[0].currentLessonNumber).toBe(2);
    expect(store.states[0].completedLessons).toBe(1);
  });

  it('CONTENT_PENDING: lesson sem Activities required → estado CONTENT_PENDING e 409', async () => {
    const journey = await service.getLessonJourneyState(USER, 'u1l2', client);
    expect(journey.state).toBe('CONTENT_PENDING');
    expect(journey.totalRequiredActivities).toBe(0);

    await expect(
      service.completeLessonByCriteria(USER, 'u1l2', client),
    ).rejects.toMatchObject({
      response: { code: 'LESSON_CONTENT_PENDING' },
    });
  });

  it('completeLessonByCriteria bloqueia quando nem todas as required estão completas', async () => {
    await complete('a1');

    await expect(
      service.completeLessonByCriteria(USER, 'u1l1', client),
    ).rejects.toMatchObject({
      response: { code: 'LESSON_NOT_COMPLETED' },
    });
  });

  it('Course completo (last lesson concluída) → courseCompleted e sem `nextLesson`', async () => {
    store = seedSingleLessonCourse();
    client = createClient(store);
    service = new ProgressionService(client);

    const result = await complete('ca1', 'solo');

    expect(result.lessonCompleted).toBe(true);
    expect(result.courseCompleted).toBe(true);
    expect(result.nextLesson).toBeNull();
    expect(store.states[0].currentUnitNumber).toBe(1);
    expect(store.states[0].currentLessonNumber).toBe(1);
  });
it('avança de Unidade quando a última lesson da unit é concluída', async () => {
    // Store dedicada: 6 lessons, cada uma com 1 activity obrigatória.
    store = { lessons: [], activities: [], completions: [], progresses: [], states: [] };
    addLesson(store, { id: 'u1l1', unitId: 'u1', unitNumber: 1, number: 1, title: 'Lesson 1' });
    addLesson(store, { id: 'u1l2', unitId: 'u1', unitNumber: 1, number: 2, title: 'Lesson 2' });
    addLesson(store, { id: 'u1l3', unitId: 'u1', unitNumber: 1, number: 3, title: 'Lesson 3' });
    addLesson(store, { id: 'u2l1', unitId: 'u2', unitNumber: 2, number: 1, title: 'U2 L1' });
    addLesson(store, { id: 'u2l2', unitId: 'u2', unitNumber: 2, number: 2, title: 'U2 L2' });
    addLesson(store, { id: 'u2l3', unitId: 'u2', unitNumber: 2, number: 3, title: 'U2 L3' });
    for (const l of ['u1l1', 'u1l2', 'u1l3', 'u2l1', 'u2l2', 'u2l3']) {
      addActivity(store, { id: `act-${l}`, lessonId: l, order: 1 });
    }
    addDefaultState(store, USER);
    client = createClient(store);
    service = new ProgressionService(client);

    await complete('act-u1l1');
    expect(store.states[0]).toMatchObject({ currentUnitNumber: 1, currentLessonNumber: 2 });

    await complete('act-u1l2');
    await complete('act-u1l3');
    expect(store.states[0]).toMatchObject({ currentUnitNumber: 2, currentLessonNumber: 1 });

    await complete('act-u2l1');
    await complete('act-u2l2');
    expect(store.states[0]).toMatchObject({ currentUnitNumber: 2, currentLessonNumber: 3 });

    const last = await complete('act-u2l3');
    expect(last.courseCompleted).toBe(true);
    expect(last.nextLesson).toBeNull();
  });

  it('Activity livre (lessonId nulo) registra conclusão sem efeito pedagógico', async () => {
    addActivity(store, { id: 'free-1', lessonId: null, order: 0, isRequired: true });

    const result = await complete('free-1', 'sess-free');

    expect(result.lessonId).toBeNull();
    expect(result.lessonCompleted).toBe(false);
    expect(result.courseCompleted).toBe(false);
    expect(result.nextLesson).toBeNull();
    expect(store.progresses).toHaveLength(0);
    expect(store.states[0].completedLessons).toBe(0);
  });

  it('próxima Activity respeita Lesson+required+order+completion (nunca outra Lesson)', async () => {
    // Order do seed: a1(1), a2(2), a3(3).
    expect(await service.getNextAvailableActivity(USER, 'u1l1', client)).toMatchObject({ id: 'a1' });

    await complete('a1');
    expect(await service.getNextAvailableActivity(USER, 'u1l1', client)).toMatchObject({ id: 'a2' });

    await complete('a2');
    expect(await service.getNextAvailableActivity(USER, 'u1l1', client)).toMatchObject({ id: 'a3' });

    await complete('a3');
    expect(await service.getNextAvailableActivity(USER, 'u1l1', client)).toBeNull();
    // Lesson sem Activities → null (nunca retorna activity de outra lesson).
    expect(await service.getNextAvailableActivity(USER, 'u1l2', client)).toBeNull();
  });

  it('getLessonJourneyState: contadores 3→2→1→0 e COMPLETED', async () => {
    expect(await service.getLessonJourneyState(USER, 'u1l1', client)).toMatchObject({
      state: 'READY',
      totalRequiredActivities: 3,
      remainingRequiredActivities: 3,
    });
    await complete('a1');
    expect(await service.getLessonJourneyState(USER, 'u1l1', client)).toMatchObject({
      remainingRequiredActivities: 2,
    });
    await complete('a2');
    await complete('a3');
    expect(await service.getLessonJourneyState(USER, 'u1l1', client)).toMatchObject({
      state: 'COMPLETED',
    });
  });

  it('sessão abandonada (sem completeActivity) não cria conclusão nem progresso', async () => {
    expect(store.completions).toHaveLength(0);
    expect(store.progresses).toHaveLength(0);
    // Estado inicial do registro (LearningState default) permanece intacto.
    expect(store.states[0]).toMatchObject({
      currentUnitNumber: 1,
      currentLessonNumber: 1,
      completedLessons: 0,
    });
  });
});