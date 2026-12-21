import * as admin from 'firebase-admin';
import type { DocumentReference, Firestore } from 'firebase-admin/firestore';
import * as logger from 'firebase-functions/logger';
import { lastDayOf, Period, periods } from './calendar';
import { classSheetOf, ClassTerm, lostClasses, readClasses } from './classes';
import { lostTooMuch, readTimetable, Term, termIdsOf } from './timetable';
import { readFirstSheet } from './xls';

const site = 'https://registrar.nu.edu.kz';
const termsRead = 2;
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

export async function readCampus(source: RoomSource, now: number): Promise<Campus> {
  const ids = termIdsOf(await source.page()).slice(0, termsRead);
  if (ids.length === 0) throw new Error('registrar lists no terms');
  const read: { madeAt: string; term: Term; classes: ClassTerm }[] = [];
  for (const id of ids) {
    await source.pause();
    const sheet = classSheetOf(readFirstSheet(await source.file(id)), (counts) => {
      logger.info('timetable rows', { termId: id, ...counts });
    });
    read.push({ ...readTimetable(id, sheet), classes: readClasses(id, sheet) });
  }
  const today = campusDate(now);
  const running = <T extends { from: string; to: string }>(terms: T[]): Schedule<T> => ({
    version: 1,
    madeAt: read[0].madeAt,
    terms: terms.filter((term) => lastDayOf(term.to) >= today).sort((a, b) => a.from.localeCompare(b.from)),
    periods,
  });
  return {
    rooms: running(read.map(({ madeAt, term }) => ({ ...term, madeAt }))),
    classes: running(read.map(({ madeAt, classes }) => ({ ...classes, madeAt }))),
  };
}

// a newer file with the same classes is no change
const contentOf = ({ terms, periods: dates }: Schedule<Dated>) =>
  JSON.stringify([terms.map((term) => ({ ...term, madeAt: undefined })), dates]);

type Planned = { target: DocumentReference; data: Record<string, unknown>; changed: boolean };

function plan<T extends Dated>(
  target: DocumentReference,
  stored: string | undefined,
  read: Schedule<T>,
  isLost: (before: T | undefined, after: T) => boolean,
  now: number,
): Planned {
  const previous = stored ? (JSON.parse(stored) as Schedule<T>) : undefined;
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
  // a term that still runs stays when the page no longer names it
  const today = campusDate(now);
  const unnamed = previous?.terms.filter(
    ({ id, to }) => lastDayOf(to) >= today && !read.terms.some((term) => term.id === id),
  ) ?? [];
  const next = { ...read, terms: [...read.terms, ...unnamed].sort((a, b) => a.from.localeCompare(b.from)) };
  const teaching = next.terms.some(({ from, to }) => from <= today && today <= to);
  const older = ({ madeAt }: Dated) => Date.parse(madeAt ?? previous?.madeAt ?? read.madeAt) < now - maxAgeMs;
  if (teaching && next.terms.every(older)) {
    throw new StaleTimetableError('all timetable files are over four days old during teaching');
  }
  return {
    target,
    data: { data: JSON.stringify(next), checkedAt: admin.firestore.Timestamp.fromMillis(now) },
    changed: !previous || contentOf(previous) !== contentOf(next),
  };
}

// anything odd throws, and the copies the app already has stay, both of the same hour
export async function syncRooms(db: Firestore, source: RoomSource, now: number): Promise<boolean> {
  const { rooms, classes } = await readCampus(source, now);
  const targets = [db.doc('roomSchedule/current'), db.doc('classSchedule/current')];
  return db.runTransaction(async (transaction) => {
    const [oldRooms, oldClasses] = (await transaction.getAll(...targets)).map(
      (snapshot) => snapshot.data()?.data as string | undefined,
    );
    const planned = [
      plan(targets[0], oldRooms, rooms, lostTooMuch, now),
      plan(targets[1], oldClasses, classes, lostClasses, now),
    ];
    for (const { target, data } of planned) transaction.set(target, data);
    return planned.some(({ changed }) => changed);
  });
}
