import * as admin from 'firebase-admin';
import type { DocumentReference, Firestore } from 'firebase-admin/firestore';
import { Period, periods } from './calendar';
import { ClassTerm, lostClasses, readClasses } from './classes';
import { lostTooMuch, readTimetable, Term, termIdsOf } from './timetable';
import { readFirstSheet } from './xls';

const site = 'https://registrar.nu.edu.kz';
const termsRead = 2;
// robots.txt of the site asks for it
const pauseMs = 10_000;
const fetchTimeoutMs = 60_000;
const maxFileBytes = 6 * 1024 * 1024;

type Schedule<T> = { version: 1; madeAt: string; terms: T[]; periods: Period[] };
export type RoomSchedule = Schedule<Term>;
export type ClassSchedule = Schedule<ClassTerm>;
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
    const sheet = readFirstSheet(await source.file(id));
    read.push({ ...readTimetable(id, sheet), classes: readClasses(id, sheet) });
  }
  const today = campusDate(now);
  const running = <T extends { from: string; to: string }>(terms: T[]): Schedule<T> => ({
    version: 1,
    madeAt: read[0].madeAt,
    terms: terms.filter((term) => term.to >= today).sort((a, b) => a.from.localeCompare(b.from)),
    periods,
  });
  return { rooms: running(read.map(({ term }) => term)), classes: running(read.map(({ classes }) => classes)) };
}

const contentOf = ({ terms, periods: dates }: Schedule<unknown>) => JSON.stringify([terms, dates]);

async function store<T extends { id: string; from: string; to: string }>(
  target: DocumentReference,
  read: Schedule<T>,
  isLost: (before: T | undefined, after: T) => boolean,
  now: number,
): Promise<boolean> {
  const stored = (await target.get()).data()?.data as string | undefined;
  const previous = stored ? (JSON.parse(stored) as Schedule<T>) : undefined;
  if (previous && Date.parse(previous.madeAt) > Date.parse(read.madeAt)) throw new Error('registrar sent an older file');
  // a term that still runs stays when the page no longer names it
  const today = campusDate(now);
  const unnamed = previous?.terms.filter(({ id, to }) => to >= today && !read.terms.some((term) => term.id === id)) ?? [];
  const next = {
    ...read,
    terms: [...read.terms, ...unnamed].sort((a, b) => a.from.localeCompare(b.from)),
  };
  for (const term of next.terms) {
    if (isLost(previous?.terms.find(({ id }) => id === term.id), term)) {
      throw new Error(`term ${term.id} lost too many lessons`);
    }
  }
  const checkedAt = admin.firestore.Timestamp.fromMillis(now);
  if (previous && contentOf(previous) === contentOf(next)) {
    await target.update({ checkedAt });
    return false;
  }
  await target.set({ data: JSON.stringify(next), checkedAt });
  return true;
}

// anything odd throws, and the copy the app already has stays
export async function syncRooms(db: Firestore, source: RoomSource, now: number): Promise<boolean> {
  const { rooms, classes } = await readCampus(source, now);
  const changed = [
    await store(db.doc('roomSchedule/current'), rooms, lostTooMuch, now),
    await store(db.doc('classSchedule/current'), classes, lostClasses, now),
  ];
  return changed.includes(true);
}
