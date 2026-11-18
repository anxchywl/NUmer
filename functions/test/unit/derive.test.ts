import { Contribution, dayKeyOf, derivePayload, splitPayload, UserFields } from '../../src/aggregates/derive';
import { CourseLabel, labelOf, labelsOfCourses } from '../../src/aggregates/labels';

const now = new Date('2026-11-25T10:00:00Z');
const user: UserFields = { profileName: 'Ann', avatarIndex: 2, avatarColorValue: 7, timezoneOffsetMinutes: 0 };

function contribution(sessionId: string, day: string, seconds: number, courseId = 'math'): Contribution {
  return { sessionId, courseId, day, seconds };
}

const visible = new Map<string, CourseLabel>([
  ['math', { name: 'Math', colorValue: 1 }],
  ['art', { name: 'Art', colorValue: 2 }],
]);

function derive(
  contributions: Contribution[],
  hidden: string[] = [],
  fields: UserFields = user,
  labels: ReadonlyMap<string, CourseLabel> = visible,
) {
  return derivePayload({ userId: 'u1', user: fields, hiddenCourseIds: new Set(hidden), labels, contributions, now });
}

describe('derivePayload', () => {
  it('sums today, the week since monday and the calendar month', () => {
    const payload = derive([
      contribution('s1', '2026-11-25', 100),
      contribution('s2', '2026-11-23', 200),
      contribution('s3', '2026-11-10', 400),
      contribution('s4', '2026-10-30', 800),
    ]);
    expect(payload.totals).toEqual({ today: 100, last7Days: 300, lastMonth: 700 });
  });

  it('excludes hidden courses everywhere', () => {
    const payload = derive([
      contribution('s1', '2026-11-25', 100),
      contribution('s2', '2026-11-25', 1600, 'art'),
    ], ['art']);
    expect(payload.totals).toEqual({ today: 100, last7Days: 100, lastMonth: 100 });
    expect(payload.dailyBreakdown.find(e => e.date === '2026-11-25')?.seconds).toBe(100);
  });

  it('lists 35 zero filled days ending today', () => {
    const payload = derive([contribution('s1', '2026-11-01', 50), contribution('s2', '2026-11-01', 25)]);
    expect(payload.dailyBreakdown).toHaveLength(35);
    expect(payload.dailyBreakdown[0].date).toBe('2026-10-22');
    expect(payload.dailyBreakdown[34].date).toBe('2026-11-25');
    expect(payload.dailyBreakdown.filter(e => e.seconds > 0)).toEqual([{ date: '2026-11-01', seconds: 75 }]);
  });

  it('reports the latest visible study day', () => {
    expect(derive([]).lastStudyDate).toBe('');
    const payload = derive([
      contribution('s1', '2026-11-20', 10),
      contribution('s2', '2026-11-24', 10, 'art'),
      contribution('s3', '2026-11-12', 10),
    ], ['art']);
    expect(payload.lastStudyDate).toBe('2026-11-20');
  });

  it('moves a session across midnight with the timezone offset', () => {
    const startMs = Date.parse('2026-11-24T22:00:00Z');
    const east = { ...user, timezoneOffsetMinutes: 180 };
    const local = derive([contribution('s1', dayKeyOf(startMs, 180), 60)], [], east);
    expect(local.totals.today).toBe(60);
    expect(local.lastStudyDate).toBe('2026-11-25');
    const utc = derive([contribution('s1', dayKeyOf(startMs, 0), 60)]);
    expect(utc.totals.today).toBe(0);
    expect(utc.lastStudyDate).toBe('2026-11-24');
  });

  it('keeps the legacy profile defaults', () => {
    const payload = derive([], [], { timezoneOffsetMinutes: '300' });
    expect(payload).toMatchObject({
      userId: 'u1',
      name: '',
      avatarIndex: null,
      avatarColorValue: 0xFF6366F1,
      timezoneOffsetMinutes: 0,
    });
  });

  describe('course breakdown', () => {
    const history = [
      contribution('s1', '2026-11-23', 100, 'math'),
      contribution('s2', '2026-11-23', 50, 'math'),
      contribution('s3', '2026-11-23', 30, 'art'),
      contribution('s4', '2026-11-24', 200, 'art'),
      contribution('s5', '2026-11-25', 400, 'math'),
      contribution('s6', '2026-11-25', 0, 'art'),
    ];

    it('lists seconds per visible course and day', () => {
      const payload = derive(history);
      expect(payload.courses).toEqual([
        { id: 'art', name: 'Art', colorValue: 2 },
        { id: 'math', name: 'Math', colorValue: 1 },
      ]);
      expect(payload.courseDaily).toEqual([
        { date: '2026-11-23', courseId: 'art', seconds: 30 },
        { date: '2026-11-23', courseId: 'math', seconds: 150 },
        { date: '2026-11-24', courseId: 'art', seconds: 200 },
        { date: '2026-11-25', courseId: 'math', seconds: 400 },
      ]);
    });

    it('leaves hidden, deleted and missing courses out of both fields', () => {
      const labels = labelsOfCourses([
        { id: 'math', data: () => ({ name: 'Math', colorValue: 1 }) },
        { id: 'secret', data: () => ({ name: 'Secret', colorValue: 3, hiddenFromLeaderboard: true }) },
        { id: 'gone', data: () => ({ name: 'Gone', colorValue: 4, deleted: true }) },
      ]);
      const payload = derive([
        contribution('s1', '2026-11-25', 100, 'math'),
        contribution('s2', '2026-11-25', 200, 'secret'),
        contribution('s3', '2026-11-25', 300, 'gone'),
        contribution('s4', '2026-11-25', 400, 'missing'),
      ], ['secret'], user, labels);
      expect(payload.courses).toEqual([{ id: 'math', name: 'Math', colorValue: 1 }]);
      expect(payload.courseDaily).toEqual([{ date: '2026-11-25', courseId: 'math', seconds: 100 }]);
      expect(payload.totals.today).toBe(800);
    });

    it('keeps the existing fields unchanged', () => {
      const withCourses = derive(history);
      const withoutCourses = derive(history, [], user, new Map());
      const { courses, courseDaily, ...rest } = withCourses;
      const { courses: none, courseDaily: noDays, ...restWithout } = withoutCourses;
      expect(none).toEqual([]);
      expect(noDays).toEqual([]);
      expect(courses).toHaveLength(2);
      expect(courseDaily).toHaveLength(4);
      expect(rest).toEqual(restWithout);
      expect(rest.totals).toEqual({ today: 400, last7Days: 780, lastMonth: 780 });
    });

    it('keeps only the 35 listed days', () => {
      const payload = derive([
        contribution('s1', '2026-10-21', 100),
        contribution('s2', '2026-10-22', 200),
        contribution('s3', '2026-11-26', 300),
      ]);
      expect(payload.courseDaily).toEqual([{ date: '2026-10-22', courseId: 'math', seconds: 200 }]);
    });

    it('splits the course fields away from the stats document', () => {
      const payload = derive(history);
      const { stats, breakdown } = splitPayload(payload);
      expect(stats).not.toHaveProperty('courses');
      expect(stats).not.toHaveProperty('courseDaily');
      expect(stats.totals).toEqual(payload.totals);
      expect(breakdown).toEqual({
        userId: 'u1',
        timezoneOffsetMinutes: 0,
        courses: payload.courses,
        courseDaily: payload.courseDaily,
      });
    });

    it('cuts names over 100 characters', () => {
      const long = 'a'.repeat(99) + '\u{1F600}' + 'b'.repeat(20);
      expect(Array.from(labelOf({ name: long, colorValue: 5 })!.name)).toHaveLength(100);
      expect(labelOf({ name: long })!.name.endsWith('\u{1F600}')).toBe(true);
      expect(labelOf({ name: 'short', colorValue: 'x' })).toEqual({ name: 'short', colorValue: 0 });
      expect(labelOf({ colorValue: 7 })).toEqual({ name: '', colorValue: 7 });
    });
  });
});
