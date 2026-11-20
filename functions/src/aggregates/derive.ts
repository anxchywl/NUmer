import { DocumentData } from 'firebase-admin/firestore';
import { CourseLabel, cutName } from './labels';

export const MAX_DAY_SECONDS = 86_400;
const MIN_OFFSET_MINUTES = -720;
const MAX_OFFSET_MINUTES = 840;

export interface UserFields {
  profileName?: unknown;
  avatarIndex?: unknown;
  avatarColorValue?: unknown;
  timezoneOffsetMinutes?: unknown;
}

export interface Contribution {
  sessionId: string;
  courseId: string;
  day: string;
  seconds: number;
}

export interface DeriveInput {
  userId: string;
  user: UserFields;
  hiddenCourseIds: ReadonlySet<string>;
  labels: ReadonlyMap<string, CourseLabel>;
  contributions: Contribution[];
  now: Date;
}

export interface CourseEntry {
  id: string;
  name: string;
  colorValue: number;
}

export interface CourseDay {
  date: string;
  courseId: string;
  seconds: number;
}

export interface AggregatePayload {
  userId: string;
  name: string;
  avatarIndex: unknown;
  avatarColorValue: unknown;
  timezoneOffsetMinutes: number;
  totals: { today: number; last7Days: number; lastMonth: number };
  dailyBreakdown: { date: string; seconds: number }[];
  lastStudyDate: string;
  courses: CourseEntry[];
  courseDaily: CourseDay[];
}

export type StatsPayload = Omit<AggregatePayload, 'courses' | 'courseDaily'>;

export interface BreakdownPayload {
  userId: string;
  timezoneOffsetMinutes: number;
  courses: CourseEntry[];
  courseDaily: CourseDay[];
}

// course names stay out of the group documents, which non-members of a public group may read
export function splitPayload(payload: AggregatePayload): { stats: StatsPayload; breakdown: BreakdownPayload } {
  const { courses, courseDaily, ...stats } = payload;
  return {
    stats,
    breakdown: { userId: payload.userId, timezoneOffsetMinutes: payload.timezoneOffsetMinutes, courses, courseDaily },
  };
}

export function userFieldsOf(data: DocumentData | undefined): UserFields {
  const profile = data || {};
  return {
    profileName: profile.profileName,
    avatarIndex: profile.avatarIndex,
    avatarColorValue: profile.avatarColorValue,
    timezoneOffsetMinutes: profile.timezoneOffsetMinutes,
  };
}

export function timezoneOf(user: UserFields): number {
  if (!Number.isFinite(user.timezoneOffsetMinutes)) return 0;
  return Math.min(MAX_OFFSET_MINUTES, Math.max(MIN_OFFSET_MINUTES, Number(user.timezoneOffsetMinutes)));
}

export function dayKeyOf(utcMs: number, timezoneOffsetMinutes: number): string {
  return new Date(utcMs + timezoneOffsetMinutes * 60 * 1000).toISOString().slice(0, 10);
}

export function localDays(timezoneOffsetMinutes: number, now: Date) {
  const offsetMs = timezoneOffsetMinutes * 60 * 1000;
  const shiftedNow = new Date(now.getTime() + offsetMs);

  const todayStartLocal = new Date(Date.UTC(
    shiftedNow.getUTCFullYear(),
    shiftedNow.getUTCMonth(),
    shiftedNow.getUTCDate(),
    0, 0, 0, 0
  ));

  const weekday = shiftedNow.getUTCDay();
  const daysFromMonday = (weekday + 6) % 7;
  const mondayStartLocal = new Date(Date.UTC(
    shiftedNow.getUTCFullYear(),
    shiftedNow.getUTCMonth(),
    shiftedNow.getUTCDate() - daysFromMonday,
    0, 0, 0, 0
  ));

  const monthStartLocal = new Date(Date.UTC(
    shiftedNow.getUTCFullYear(),
    shiftedNow.getUTCMonth(),
    1,
    0, 0, 0, 0
  ));

  const breakdownStartLocal = new Date(todayStartLocal.getTime() - 34 * 24 * 3600 * 1000);

  return {
    shiftedNow,
    breakdownStartLocal,
    breakdownQueryStart: new Date(breakdownStartLocal.getTime() - offsetMs),
    todayKey: todayStartLocal.toISOString().slice(0, 10),
    mondayKey: mondayStartLocal.toISOString().slice(0, 10),
    monthKey: monthStartLocal.toISOString().slice(0, 10),
    windowStartDay: breakdownStartLocal.toISOString().slice(0, 10),
  };
}

export function windowStartDay(timezoneOffsetMinutes: number, now: Date): string {
  return localDays(timezoneOffsetMinutes, now).windowStartDay;
}

// only visible courses and only the 35 listed days, which bounds the document size
export function courseBreakdown(input: DeriveInput, startDay: string, todayKey: string) {
  const byKey = new Map<string, CourseDay>();
  const visible = (id: string) => input.labels.has(id) && !input.hiddenCourseIds.has(id);
  for (const { courseId, day, seconds } of input.contributions) {
    if (!visible(courseId) || day < startDay || day > todayKey || seconds <= 0) continue;
    const key = `${day}/${courseId}`;
    const entry = byKey.get(key);
    if (entry) {
      entry.seconds += seconds;
    } else {
      byKey.set(key, { date: day, courseId, seconds });
    }
  }
  for (const entry of byKey.values()) entry.seconds = Math.min(entry.seconds, MAX_DAY_SECONDS);
  const courseDaily = [...byKey.values()].sort((a, b) =>
    a.date === b.date ? compare(a.courseId, b.courseId) : compare(a.date, b.date));
  const ids = [...new Set(courseDaily.map(e => e.courseId))].sort(compare);
  const courses = ids.map(id => {
    const label = input.labels.get(id) as CourseLabel;
    return { id, name: label.name, colorValue: label.colorValue };
  });
  return { courses, courseDaily };
}

function compare(a: string, b: string): number {
  if (a === b) return 0;
  return a < b ? -1 : 1;
}

export function derivePayload(input: DeriveInput): AggregatePayload {
  const { user } = input;
  const timezoneOffsetMinutes = timezoneOf(user);
  const days = localDays(timezoneOffsetMinutes, input.now);

  // a session dated after today counts once its day comes, and no day holds more than a day
  const dailyMap = new Map<string, number>();
  for (const { courseId, day, seconds } of input.contributions) {
    if (input.hiddenCourseIds.has(courseId) || day > days.todayKey) continue;
    dailyMap.set(day, Math.min(MAX_DAY_SECONDS, (dailyMap.get(day) || 0) + seconds));
  }

  let totalToday = 0, total7 = 0, totalMonth = 0;
  let lastStudyDate = '';
  // a local day key compares like the legacy utc instant against the local period start
  for (const [day, seconds] of dailyMap) {
    if (day > lastStudyDate) lastStudyDate = day;
    if (day >= days.monthKey) totalMonth += seconds;
    if (day >= days.mondayKey) total7 += seconds;
    if (day >= days.todayKey) totalToday += seconds;
  }

  const dailyBreakdown: { date: string; seconds: number }[] = [];
  for (let d = new Date(days.breakdownStartLocal); d <= days.shiftedNow; d.setDate(d.getDate() + 1)) {
    const key = d.toISOString().slice(0, 10);
    dailyBreakdown.push({ date: key, seconds: dailyMap.get(key) || 0 });
  }

  const breakdown = courseBreakdown(input, days.windowStartDay, days.todayKey);
  return {
    userId: input.userId,
    name: cutName(user.profileName),
    avatarIndex: user.avatarIndex ?? null,
    avatarColorValue: user.avatarColorValue ?? 0xFF6366F1,
    timezoneOffsetMinutes,
    totals: {
      today: totalToday,
      last7Days: total7,
      lastMonth: totalMonth,
    },
    dailyBreakdown,
    lastStudyDate,
    courses: breakdown.courses,
    courseDaily: breakdown.courseDaily,
  };
}
