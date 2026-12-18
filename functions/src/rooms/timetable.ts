import { portalRooms } from './portal_rooms';

const wantedColumns = ['Start date', 'End date', 'Days', 'Time', 'Room'] as const;
const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
const dayLetters = 'MTWRFSU';
const hallBlock = 'halls';
const minRooms = 20;
const minKeptShare = 0.7;

// seats is 0 and lessons are empty for a room known only from the portal
// weekday from 1 for monday, minutes of the day, first and last date
export type Lesson = [day: number, from: number, to: number, first: string, last: string];
export type Room = { name: string; block: string; seats: number; portal: boolean; lessons: Lesson[] };
export type Term = { id: string; from: string; to: string; rooms: Room[] };
export type Timetable = { madeAt: string; term: Term };
export type Sheet = { column: Record<string, number>; rows: string[][]; madeAt: string };

function dateOf(cell: string): string | null {
  const [, day, month, year] = /^(\d{1,2})-([A-Z]{3})-(\d{2})$/i.exec(cell) ?? [];
  const index = months.indexOf((month ?? '').toUpperCase());
  if (index < 0) return null;
  return `20${year}-${String(index + 1).padStart(2, '0')}-${day.padStart(2, '0')}`;
}

function minutesOf(text: string): number | null {
  const [, hour, minute, half] = /^(\d{1,2}):(\d{2}) ([AP])M$/i.exec(text.trim()) ?? [];
  if (!half) return null;
  return (Number(hour) % 12) * 60 + Number(minute) + (half.toUpperCase() === 'P' ? 12 * 60 : 0);
}

function blockOf(name: string): string {
  return (
    /^(\d+E?)\./.exec(name)?.[1] ??
    /^\((C\d+)\)/.exec(name)?.[1] ??
    (name.startsWith('NUSOM ') ? 'NUSOM' : hallBlock)
  );
}

function placeOf(cell: string): Pick<Room, 'name' | 'block' | 'seats'> | null {
  const [, name, seats] = /^(.+?)\s*- cap:(\d+)$/.exec(cell) ?? [];
  if (!name || /^(online|tba|nusom building)$/i.test(name)) return null;
  return { name, block: blockOf(name), seats: Number(seats) };
}

export function lessonsOf(row: string[], column: Record<string, number>): Lesson[] {
  const cell = (name: string) => row[column[name]] ?? '';
  const [from, to] = cell('Time').split('-').map(minutesOf);
  const first = dateOf(cell('Start date'));
  const last = dateOf(cell('End date'));
  if (from == null || to == null || to <= from || !first || !last) return [];
  return [...cell('Days').replace(/\s/g, '')].flatMap((letter): Lesson[] => {
    const day = dayLetters.indexOf(letter);
    return day < 0 ? [] : [[day + 1, from, to, first, last]];
  });
}

export function mostCommon(values: string[]): string {
  const counts = new Map<string, number>();
  for (const value of values) counts.set(value, (counts.get(value) ?? 0) + 1);
  return [...counts].sort((a, b) => b[1] - a[1])[0][0];
}

function compareLessons(a: Lesson, b: Lesson): number {
  return a[0] - b[0] || a[1] - b[1] || a[2] - b[2] || a[3].localeCompare(b[3]) || a[4].localeCompare(b[4]);
}

export function sheetOf(sheet: string[][], wanted: readonly string[]): Sheet {
  // the registrar mixes in spaces that do not break
  const rows = sheet.map((row) => Array.from(row, (cell) => (cell ?? '').replace(/\s+/g, ' ').trim()));
  const headerAt = rows.findIndex((row) => wanted.every((name) => row.includes(name)));
  if (headerAt < 0) throw new Error('timetable has other columns');
  const madeAt = rows.slice(0, headerAt).flat().find((cell) => /^\d{4}-\d\d-\d\d \d\d:\d\d/.test(cell));
  if (!madeAt) throw new Error('timetable has no date');
  return {
    column: Object.fromEntries(wanted.map((name) => [name, rows[headerAt].indexOf(name)])),
    rows: rows.slice(headerAt + 1),
    // the registrar writes the time of astana
    madeAt: `${madeAt.slice(0, 16).replace(' ', 'T')}:00+05:00`,
  };
}

// course names, teachers and head counts are left behind here
export function readTimetable(id: string, sheet: string[][]): Timetable {
  const { column, rows, madeAt } = sheetOf(sheet, wantedColumns);
  const rooms = new Map<string, Room>();
  for (const row of rows) {
    const place = placeOf(row[column.Room] ?? '');
    if (!place) continue;
    const lessons = lessonsOf(row, column);
    if (lessons.length === 0) continue;
    const room = rooms.get(place.name) ?? { ...place, portal: portalRooms.has(place.name), lessons: [] };
    room.lessons.push(...lessons);
    rooms.set(place.name, room);
  }
  if (rooms.size < minRooms) throw new Error(`timetable has only ${rooms.size} rooms`);

  const all = [...rooms.values()].flatMap((room) => room.lessons);
  for (const room of rooms.values()) {
    const unique = new Map(room.lessons.map((lesson) => [lesson.join(), lesson]));
    room.lessons = [...unique.values()].sort(compareLessons);
  }
  // the portal books rooms the timetable never names, without lessons they count as unknown
  for (const name of portalRooms) {
    if (!rooms.has(name)) rooms.set(name, { name, block: blockOf(name), seats: 0, portal: true, lessons: [] });
  }
  return {
    madeAt,
    term: {
      id,
      from: mostCommon(all.map((lesson) => lesson[3])),
      to: mostCommon(all.map((lesson) => lesson[4])),
      rooms: [...rooms.values()].sort((a, b) => a.name.localeCompare(b.name, 'en', { numeric: true })),
    },
  };
}

// half a file must not empty the campus
export function lostTooMuch(before: Term | undefined, after: Term): boolean {
  if (!before) return false;
  const lessons = (term: Term) => term.rooms.reduce((sum, room) => sum + room.lessons.length, 0);
  return (
    after.rooms.length < before.rooms.length * minKeptShare || lessons(after) < lessons(before) * minKeptShare
  );
}

// the newest terms stand first on the page, the whole term before its schools
export function termIdsOf(page: string): string[] {
  const ids = page
    .split(/Course schedules for/i)
    .slice(1)
    .map((part) => /xls_school_schedule_by_term(?:&amp;|&)termid=(\d+)/.exec(part)?.[1])
    .filter((id): id is string => id !== undefined);
  return [...new Set(ids)];
}
