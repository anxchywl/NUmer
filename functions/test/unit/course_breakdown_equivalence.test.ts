import { Timestamp } from 'firebase-admin/firestore';
import { Contribution, derivePayload, windowStartDay } from '../../src/aggregates/derive';
import { labelsOfCourses } from '../../src/aggregates/labels';
import { contributionOf } from '../../src/aggregates/ledger';

const TZ = 300;
const OFFSET_MS = TZ * 60 * 1000;
const DAY_MS = 24 * 3600 * 1000;

type Period = 'today' | 'week' | 'month';

interface Course {
  id: string;
  name: string;
  colorValue: number;
  hiddenFromLeaderboard: boolean;
  deleted: boolean;
}

interface Session {
  id: string;
  courseId: string;
  startUtcMs: number;
  endUtcMs: number;
  seconds: number;
  deleted: boolean;
}

const COURSES: Course[] = [
  { id: 'c0', name: 'Algebra', colorValue: 11, hiddenFromLeaderboard: false, deleted: false },
  { id: 'c1', name: 'Biology', colorValue: 12, hiddenFromLeaderboard: false, deleted: false },
  { id: 'c2', name: 'Diary', colorValue: 13, hiddenFromLeaderboard: true, deleted: false },
  { id: 'c3', name: 'Old', colorValue: 14, hiddenFromLeaderboard: false, deleted: true },
];

function mulberry32(seed: number) {
  let a = seed;
  return () => {
    a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function localMidnightUtcMs(utcMs: number): number {
  const shifted = new Date(utcMs + OFFSET_MS);
  return Date.UTC(shifted.getUTCFullYear(), shifted.getUTCMonth(), shifted.getUTCDate()) - OFFSET_MS;
}

// no session crosses a local midnight and none ends after now
function history(seed: number, now: Date, count: number): Session[] {
  const rng = mulberry32(seed);
  const todayStart = localMidnightUtcMs(now.getTime());
  const sessions: Session[] = [];
  while (sessions.length < count) {
    const dayStart = todayStart - Math.floor(rng() * 40) * DAY_MS;
    const seconds = 60 + Math.floor(rng() * 5400);
    const startUtcMs = dayStart + Math.floor(rng() * (DAY_MS - seconds * 1000));
    const endUtcMs = startUtcMs + seconds * 1000;
    if (endUtcMs > now.getTime()) continue;
    sessions.push({
      id: `s${sessions.length}`,
      courseId: COURSES[Math.floor(rng() * COURSES.length)].id,
      startUtcMs,
      endUtcMs,
      seconds,
      deleted: rng() < 0.1,
    });
  }
  return sessions;
}

// port of _getStartDate in group_service.dart, with the device clock at the owner's offset
function periodStartUtcMs(now: Date, period: Period): number {
  const today = localMidnightUtcMs(now.getTime());
  if (period === 'today') return today;
  const local = new Date(now.getTime() + OFFSET_MS);
  if (period === 'week') return today - ((local.getUTCDay() + 6) % 7) * DAY_MS;
  return Date.UTC(local.getUTCFullYear(), local.getUTCMonth(), 1) - OFFSET_MS;
}

// port of _calculateStatsFromSessions; deleted courses drop out as D-43 decides
function sheetStats(sessions: Session[], courses: Course[], now: Date, period: Period) {
  const courseMap = new Map(courses.filter(c => !c.deleted).map(c => [c.id, c]));
  const start = periodStartUtcMs(now, period);
  let totalSeconds = 0;
  const subjects: Record<string, { name: string; colorValue: number; seconds: number }> = {};
  for (const s of sessions) {
    if (s.deleted || s.endUtcMs < start) continue;
    const course = courseMap.get(s.courseId);
    if (!course || course.hiddenFromLeaderboard) continue;
    totalSeconds += s.seconds;
    const current = subjects[s.courseId] ?? { name: course.name, colorValue: course.colorValue, seconds: 0 };
    subjects[s.courseId] = { ...current, seconds: current.seconds + s.seconds };
  }
  return { totalSeconds, subjects };
}

function aggregateOf(sessions: Session[], now: Date) {
  const startDay = windowStartDay(TZ, now);
  const contributions: Contribution[] = [];
  for (const s of sessions) {
    const data = { courseId: s.courseId, seconds: s.seconds, deleted: s.deleted, startUtc: Timestamp.fromMillis(s.startUtcMs) };
    const value = contributionOf(data, TZ, startDay);
    if (value) contributions.push({ sessionId: s.id, courseId: value.c, day: value.d, seconds: value.s });
  }
  return derivePayload({
    userId: 'u1',
    user: { profileName: 'Ann', timezoneOffsetMinutes: TZ },
    hiddenCourseIds: new Set(COURSES.filter(c => c.hiddenFromLeaderboard).map(c => c.id)),
    labels: labelsOfCourses(COURSES.map(({ id, ...rest }) => ({ id, data: () => rest }))),
    contributions,
    now,
  });
}

function dayKey(utcMs: number): string {
  return new Date(utcMs + OFFSET_MS).toISOString().slice(0, 10);
}

// what P5-04b computes: sum courseDaily from the period's first local day
function sheetFromAggregate(payload: ReturnType<typeof derivePayload>, now: Date, period: Period) {
  const startDay = dayKey(periodStartUtcMs(now, period));
  const names = new Map(payload.courses.map(c => [c.id, c]));
  let totalSeconds = 0;
  const subjects: Record<string, { name: string; colorValue: number; seconds: number }> = {};
  for (const entry of payload.courseDaily) {
    if (entry.date < startDay) continue;
    const course = names.get(entry.courseId)!;
    totalSeconds += entry.seconds;
    const current = subjects[entry.courseId] ?? { name: course.name, colorValue: course.colorValue, seconds: 0 };
    subjects[entry.courseId] = { ...current, seconds: current.seconds + entry.seconds };
  }
  return { totalSeconds, subjects };
}

const NOWS = [
  new Date('2026-11-25T10:00:00Z'),
  new Date('2026-11-29T18:30:00Z'),
  new Date('2026-12-01T06:00:00Z'),
];

describe('course breakdown equivalence with the member sheet', () => {
  NOWS.forEach((now, index) => {
    describe(`now ${now.toISOString()}`, () => {
      const sessions = history(100 + index, now, 240);
      const payload = aggregateOf(sessions, now);

      it.each<Period>(['today', 'week', 'month'])('matches for %s', period => {
        const expected = sheetStats(sessions, COURSES, now, period);
        expect(sheetFromAggregate(payload, now, period)).toEqual(expected);
      });

      it('has history in every period', () => {
        expect(sheetStats(sessions, COURSES, now, 'today').totalSeconds).toBeGreaterThan(0);
        expect(Object.keys(sheetStats(sessions, COURSES, now, 'month').subjects).sort()).toEqual(['c0', 'c1']);
        expect(payload.courses.map(c => c.id)).toEqual(['c0', 'c1']);
      });
    });
  });
});
