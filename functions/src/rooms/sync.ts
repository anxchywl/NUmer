import * as admin from 'firebase-admin';
import type { Firestore } from 'firebase-admin/firestore';
import { Period, periods } from './calendar';
import { lostTooMuch, readTimetable, Term, termIdsOf, Timetable } from './timetable';
import { readFirstSheet } from './xls';

const site = 'https://registrar.nu.edu.kz';
const termsRead = 2;
// robots.txt of the site asks for it
const pauseMs = 10_000;
const fetchTimeoutMs = 60_000;
const maxFileBytes = 6 * 1024 * 1024;

export type RoomSchedule = { version: 1; madeAt: string; terms: Term[]; periods: Period[] };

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

export async function readSchedule(source: RoomSource, now: number): Promise<RoomSchedule> {
  const ids = termIdsOf(await source.page()).slice(0, termsRead);
  if (ids.length === 0) throw new Error('registrar lists no terms');
  const read: Timetable[] = [];
  for (const id of ids) {
    await source.pause();
    read.push(readTimetable(id, readFirstSheet(await source.file(id))));
  }
  const today = campusDate(now);
  const terms = read.map(({ term }) => term).filter((term) => term.to >= today);
  terms.sort((a, b) => a.from.localeCompare(b.from));
  return { version: 1, madeAt: read[0].madeAt, terms, periods };
}

const contentOf = ({ terms, periods: dates }: RoomSchedule) => JSON.stringify([terms, dates]);

// anything odd throws, and the copy the app already has stays
export async function syncRooms(db: Firestore, source: RoomSource, now: number): Promise<boolean> {
  const target = db.collection('roomSchedule').doc('current');
  const next = await readSchedule(source, now);
  const stored = (await target.get()).data()?.data as string | undefined;
  const previous = stored ? (JSON.parse(stored) as RoomSchedule) : undefined;
  for (const term of next.terms) {
    if (lostTooMuch(previous?.terms.find(({ id }) => id === term.id), term)) {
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
