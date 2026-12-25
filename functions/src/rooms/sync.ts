import * as admin from 'firebase-admin';
import type { DocumentReference, Firestore } from 'firebase-admin/firestore';
import * as logger from 'firebase-functions/logger';
import { isRegistration, lastDayOf, Period, periods } from './calendar';
import { classSheetOf, ClassTerm, lostClasses, readClasses } from './classes';
import { lostTooMuch, readTimetable, Term, termIdsOf } from './timetable';
import { readFirstSheet } from './xls';

const site = 'https://registrar.nu.edu.kz';
const classTermsRead = 3;
const roomTermsRead = 2;
const classTermsKept = 4;
const classBytes = 900_000;
// robots.txt of the site asks for it
const pauseMs = 10_000;
const fetchTimeoutMs = 60_000;
const maxFileBytes = 6 * 1024 * 1024;
const maxAgeMs = 4 * 24 * 60 * 60 * 1000;

export class StaleTimetableError extends Error {}

// when the registrar made the file of the term
type Dated = { id: string; from: string; to: string; madeAt?: string };
type Schedule<T> = { version: 1; madeAt: string; terms: T[]; periods: Period[] };
export type RoomSchedule = Schedule<Term & Dated>;
export type ClassSchedule = Schedule<ClassTerm & Dated>;
export type Campus = { rooms: RoomSchedule; classes: ClassSchedule };

export type RoomSource = {
  page: () => Promise<string>;
  file: (termId: string) => Promise<Buffer>;
  pause: () => Promise<void>;
};

// the site drops a connection that rested through the pause, fetch says so with a TypeError
export async function fetchAgain(url: string, get: typeof fetch = fetch): Promise<Response> {
  const once = () => get(url, { signal: AbortSignal.timeout(fetchTimeoutMs) });
  try {
    return await once();
  } catch (error) {
    if (!(error instanceof TypeError)) throw error;
    return once();
  }
}

async function download(url: string): Promise<Buffer> {
  const response = await fetchAgain(url);
  if (!response.ok) throw new Error(`registrar answered ${response.status}`);
  const body = Buffer.from(await response.arrayBuffer());
  if (body.length > maxFileBytes) throw new Error('registrar sent too much');
  return body;
}

export const registrar: RoomSource = {
  page: async () => (await download(`${site}/course-schedules`)).toString('utf8'),
  file: (termId) =>
    download(
      `${site}/registrar_downloads/json?method=printDocument&name=xls_school_schedule_by_term&termid=${termId}`,
    ),
  pause: () => new Promise((resolve) => setTimeout(resolve, pauseMs)),
};

function campusDate(now: number): string {
  return new Date(now + 5 * 60 * 60 * 1000).toISOString().slice(0, 10);
}

async function sheetOf(source: RoomSource, id: string) {
  return classSheetOf(readFirstSheet(await source.file(id)), (counts) => {
    logger.info('timetable rows', { termId: id, ...counts });
  });
}

export async function readCampus(source: RoomSource, now: number): Promise<Campus> {
  const ids = termIdsOf(await source.page()).slice(0, classTermsRead);
  if (ids.length === 0) throw new Error('registrar lists no terms');
  const today = campusDate(now);
  const rooms: RoomSchedule['terms'] = [];
  const classes: (ClassTerm & { madeAt: string })[] = [];
  for (const [index, id] of ids.entries()) {
    await source.pause();
    const sheet = await sheetOf(source, id);
    classes.push({ ...readClasses(id, sheet), madeAt: sheet.madeAt });
    if (index < roomTermsRead) {
      const { term, madeAt } = readTimetable(id, sheet);
      if (lastDayOf(term.to) >= today) rooms.push({ ...term, madeAt });
    }
  }
  const header = { version: 1 as const, madeAt: classes[0].madeAt, periods };
  return {
    rooms: { ...header, terms: rooms.sort((a, b) => a.from.localeCompare(b.from)) },
    classes: { ...header, terms: classes.sort(newestFirst) },
  };
}

function newestFirst(a: Dated, b: Dated): number {
  return b.from.localeCompare(a.from) || b.id.localeCompare(a.id, 'en', { numeric: true });
}

// a newer file with the same classes is no change
const contentOf = ({ terms, periods: dates }: Schedule<Dated>) =>
  JSON.stringify([terms.map((term) => ({ ...term, madeAt: undefined })), dates]);

type Planned = { target: DocumentReference; data: Record<string, unknown>; changed: boolean };

function merge<T extends Dated>(
  read: Schedule<T>,
  previous: Schedule<T> | undefined,
  isLost: (before: T | undefined, after: T) => boolean,
  now: number,
  keepEnded = false,
): Schedule<T> {
  if (previous && Date.parse(previous.madeAt) > Date.parse(read.madeAt)) throw new Error('registrar sent an older file');
  for (const term of read.terms) {
    const before = previous?.terms.find(({ id }) => id === term.id);
    // a copy from before the terms had their own date
    const madeAt = before?.madeAt;
    if (madeAt && term.madeAt && Date.parse(madeAt) > Date.parse(term.madeAt)) {
      throw new Error(`registrar sent an older file of term ${term.id}`);
    }
    if (isLost(before, term)) throw new Error(`term ${term.id} lost too many lessons`);
  }
  const today = campusDate(now);
  const unnamed = previous?.terms.filter(
    ({ id, to }) => (keepEnded || lastDayOf(to) >= today) && !read.terms.some((term) => term.id === id),
  ) ?? [];
  const terms = [...read.terms, ...unnamed];
  const open = terms.filter(({ to }) => lastDayOf(to) >= today);
  const teaching = open.some(({ from, to }) => from <= today && today <= to);
  const older = ({ madeAt }: Dated) => Date.parse(madeAt ?? previous?.madeAt ?? read.madeAt) < now - maxAgeMs;
  if (teaching && open.every(older)) {
    throw new StaleTimetableError('all timetable files are over four days old during teaching');
  }
  return { ...read, terms };
}

export function planClasses(read: ClassSchedule, previous: ClassSchedule | undefined, now: number): ClassSchedule {
  const next = merge(read, previous, lostClasses, now, true);
  const today = campusDate(now);
  next.terms.sort(newestFirst);
  while (next.terms.length > classTermsKept || Buffer.byteLength(JSON.stringify(next)) > classBytes) {
    const oldestEnded = next.terms.filter(({ to }) => lastDayOf(to) < today).pop();
    if (!oldestEnded) throw new Error('open class terms exceed the timetable budget');
    next.terms.splice(next.terms.indexOf(oldestEnded), 1);
  }
  return next;
}

function planRooms(read: RoomSchedule, previous: RoomSchedule | undefined, now: number): RoomSchedule {
  const next = merge(read, previous, lostTooMuch, now);
  return { ...next, terms: next.terms.sort((a, b) => a.from.localeCompare(b.from)) };
}

function writePlan<T extends Dated>(
  target: DocumentReference, previous: Schedule<T> | undefined, next: Schedule<T>, now: number,
): Planned {
  return {
    target,
    data: { data: JSON.stringify(next), checkedAt: admin.firestore.Timestamp.fromMillis(now) },
    changed: !previous || contentOf(previous) !== contentOf(next),
  };
}

function storedSchedule<T>(data: string | undefined): T | undefined {
  return data ? JSON.parse(data) as T : undefined;
}

// anything odd throws, and the copies the app already has stay, both of the same hour
export async function syncRooms(db: Firestore, source: RoomSource, now: number): Promise<boolean> {
  const { rooms, classes } = await readCampus(source, now);
  const targets = [db.doc('roomSchedule/current'), db.doc('classSchedule/current')];
  return db.runTransaction(async (transaction) => {
    const [oldRooms, oldClasses] = (await transaction.getAll(...targets)).map(
      (snapshot) => snapshot.data()?.data as string | undefined,
    );
    const previousRooms = storedSchedule<RoomSchedule>(oldRooms);
    const previousClasses = storedSchedule<ClassSchedule>(oldClasses);
    const planned = [
      writePlan(targets[0], previousRooms, planRooms(rooms, previousRooms, now), now),
      writePlan(targets[1], previousClasses, planClasses(classes, previousClasses, now), now),
    ];
    for (const { target, data } of planned) transaction.set(target, data);
    return planned.some(({ changed }) => changed);
  });
}

// seats go within minutes while students register, so only the open terms are read again
export async function syncSeats(db: Firestore, source: RoomSource, now: number): Promise<boolean> {
  const today = campusDate(now);
  if (!isRegistration(today)) return false;
  const target = db.doc('classSchedule/current');
  const known = storedSchedule<ClassSchedule>((await target.get()).data()?.data);
  const open = known?.terms.filter(({ to }) => lastDayOf(to) >= today) ?? [];
  if (open.length === 0) return false;
  const terms: ClassSchedule['terms'] = [];
  for (const [index, { id }] of open.entries()) {
    if (index > 0) await source.pause();
    const sheet = await sheetOf(source, id);
    terms.push({ ...readClasses(id, sheet), madeAt: sheet.madeAt });
  }
  const read: ClassSchedule = { version: 1, madeAt: terms[0].madeAt!, terms, periods };
  return db.runTransaction(async (transaction) => {
    const previous = storedSchedule<ClassSchedule>((await transaction.get(target)).data()?.data);
    const { data, changed } = writePlan(target, previous, planClasses(read, previous, now), now);
    transaction.set(target, data);
    return changed;
  });
}
