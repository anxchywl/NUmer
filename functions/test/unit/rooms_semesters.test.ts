import { ClassSchedule, planClasses, readCampus, StaleTimetableError } from '../../src/rooms/sync';
import { xlsFile } from './xls_file';

jest.mock('firebase-functions/logger', () => ({ info: jest.fn() }));

const now = Date.parse('2027-01-20T11:00:00+05:00');
const madeAt = new Date(now).toISOString();
type Semester = ClassSchedule['terms'][number];

function term(id: string, from: string, to: string, title = ''): Semester {
  return { id, from, to, madeAt, courses: [{ code: 'CSCI 270', title, groups: [] }] };
}

function schedule(...terms: Semester[]): ClassSchedule {
  return { version: 1, madeAt, terms, periods: [] };
}

const spring = term('826', '2027-01-11', '2027-04-23');
const fall = term('825', '2026-08-10', '2026-11-27');
const summer = term('824', '2026-06-01', '2026-07-24');
const older = term('823', '2026-01-11', '2026-04-23');
const oldest = term('822', '2025-08-10', '2025-11-28');

function file(first: string, last: string): Buffer {
  return xlsFile([
    ['2027-01-20 11:00:00'],
    ['Course Abbr', 'S/T', 'Course Title', 'Start date', 'End date', 'Days', 'Time', 'Room', 'Faculty', 'Enr', 'Cap'],
    ...Array.from({ length: 20 }, (_, i) => [
      `CSCI ${i}`, '1L', 'Course', first, last, 'M', '09:00 AM-09:50 AM', `6.${i} - cap:30`, 'Teacher', '20', '30',
    ]),
  ]);
}

test('reads the first three files and archives ended terms only for classes', async () => {
  const page = ['826', '825', '824', '823'].map((id) =>
    `Course schedules for xls_school_schedule_by_term&termid=${id}`,
  ).join(' ');
  const files = [file('11-JAN-27', '23-APR-27'), file('10-AUG-26', '27-NOV-26'), file('01-JUN-26', '24-JUL-26')];
  const read = jest.fn(async (id: string) => files[826 - Number(id)]);
  const { rooms, classes } = await readCampus({ page: async () => page, file: read, pause: async () => undefined }, now);
  expect(read.mock.calls.flat()).toEqual(['826', '825', '824']);
  expect(rooms.terms.map(({ id }) => id)).toEqual(['826']);
  expect(classes.terms.map(({ id }) => id)).toEqual(['826', '825', '824']);
});

test('retains unlisted semesters up to the four newest', () => {
  const updated = { ...fall, courses: [{ ...fall.courses[0], title: 'Updated' }] };
  const next = planClasses(schedule(updated, spring), schedule(summer, oldest, fall, older), now);
  expect(next.terms).toEqual([spring, updated, summer, older]);
});

test('drops the oldest archive first by utf-8 byte size', () => {
  const largeFall = term('825', fall.from, fall.to, 'ә'.repeat(225_000));
  const largeSummer = term('824', summer.from, summer.to, 'ә'.repeat(225_000));
  const next = planClasses(schedule(spring, largeFall, largeSummer), schedule(older), now);
  expect(next.terms).toEqual([spring, largeFall]);
  expect(Buffer.byteLength(JSON.stringify(next))).toBeLessThanOrEqual(900_000);
});

test('refuses to discard an in-progress or future term to fit the budget', () => {
  const tooLarge = term('826', spring.from, spring.to, 'ә'.repeat(450_000));
  expect(() => planClasses(schedule(tooLarge), schedule(fall), now)).toThrow('exceed the timetable budget');
});

test('checks older files and missing courses even for an ended term', () => {
  const outdated = { ...fall, madeAt: '2026-12-10T15:00:00+05:00' };
  expect(() => planClasses(schedule(spring, outdated), schedule(fall), now))
    .toThrow('older file of term 825');
  expect(() => planClasses(schedule({ ...fall, courses: [] }, spring), schedule(fall), now))
    .toThrow('term 825 lost too many lessons');
  expect(() => planClasses({ ...schedule(spring), madeAt: outdated.madeAt }, schedule(spring), now))
    .toThrow('sent an older file');
});

test('checks for lost lessons when all the sections still exist', async () => {
  const xls = file('10-AUG-26', '27-NOV-26');
  const source = {
    page: async () => 'Course schedules for xls_school_schedule_by_term&termid=825',
    file: async () => xls,
    pause: async () => undefined,
  };
  const { classes } = await readCampus(source, now);
  const damaged = structuredClone(classes);
  for (const course of damaged.terms[0].courses.slice(0, 10)) {
    course.groups[0][1][0][1] = [];
  }
  expect(() => planClasses(damaged, classes, now)).toThrow('lost too many lessons');
});

test('a fresh archive cannot hide stale teaching files, which are allowed in exams', () => {
  const stale = { ...spring, madeAt: '2027-01-11T11:00:00+05:00' };
  const read = schedule(stale, fall);
  expect(() => planClasses(read, undefined, now)).toThrow(StaleTimetableError);
  expect(planClasses(read, undefined, Date.parse('2027-04-27T11:00:00+05:00')).terms).toEqual([stale, fall]);
});
