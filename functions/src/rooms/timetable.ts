import { portalRooms } from './portal_rooms';

const wantedColumns = ['Start date', 'End date', 'Days', 'Time', 'Room'] as const;
const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
const dayLetters = 'MTWRFSU';
const hallBlock = 'halls';
const minRooms = 20;
const minKeptShare = 0.7;
const maxInvalidPercent = 2;

// seats is 0 and lessons are empty for a room known only from the portal
// weekday from 1 for monday, minutes of the day, first and last date
export type Lesson = [day: number, from: number, to: number, first: string, last: string];
export type Room = { name: string; block: string; seats: number; portal: boolean; lessons: Lesson[] };
export type Term = { id: string; from: string; to: string; rooms: Room[] };
export type Timetable = { madeAt: string; term: Term };
type SheetRow = { cells: string[]; lessons: Lesson[]; taken: number; seats: number };
export type Sheet = { column: Record<string, number>; rows: SheetRow[]; madeAt: string };
export type ReadCounts = {
  rows: number;
  invalidRows: number;
  invalidTime: number;
  invalidDays: number;
  invalidEnrolled: number;
  invalidCapacity: number;
};

function dateOf(cell: string): string | null {
  const [, day, month, year] = /^(\d{1,2})-([A-Z]{3})-(\d{2})$/i.exec(cell) ?? [];
  const index = months.indexOf((month ?? '').toUpperCase());
  if (index < 0) return null;
  return `20${year}-${String(index + 1).padStart(2, '0')}-${day.padStart(2, '0')}`;
}

function minutesOf(text: string): number | null {
  const [, hour, minute, half] = /^(\d{1,2}):(\d{2}) ([AP])M$/i.exec(text.trim()) ?? [];
  if (!half || Number(hour) < 1 || Number(hour) > 12 || Number(minute) > 59) return null;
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

function hoursOf(time: string): [number, number] | null {
  const parts = time.split('-');
  if (parts.length !== 2) return null;
  const [from, end] = parts.map(minutesOf);
  if (from == null || end == null) return null;
  const to = end === 0 && from > 0 ? 24 * 60 : end;
  return from < to ? [from, to] : null;
}

function countOf(text: string): number | null {
  if (!text) return 0;
  return /^\d+$/.test(text) && Number.isSafeInteger(Number(text)) ? Number(text) : null;
}

function readRow(cells: string[], column: Record<string, number>, counts: ReadCounts): SheetRow {
  const cell = (name: string) => cells[column[name]] ?? '';
  const time = cell('Time');
  const days = [...cell('Days').replace(/\s/g, '')].map((letter) => dayLetters.indexOf(letter) + 1);
  const hours = hoursOf(time);
  const first = dateOf(cell('Start date'));
  const last = dateOf(cell('End date'));
  const taken = countOf(cell('Enr'));
  const seats = countOf(cell('Cap'));

  // the registrar also uses this marker for a section without scheduled hours
  const scheduled = time !== '' && time !== 'Online/Distant';
  const badTime = scheduled && (!hours || !first || !last || first > last);
  const badDays = days.includes(0) || (hours != null && days.length === 0);
  counts.rows++;
  if (badTime) counts.invalidTime++;
  if (badDays) counts.invalidDays++;
  if (taken == null) counts.invalidEnrolled++;
  if (seats == null) counts.invalidCapacity++;
  if (badTime || badDays || taken == null || seats == null) counts.invalidRows++;

  const lessons = hours && first && last && !badTime && !badDays
    ? days.map((day): Lesson => [day, hours[0], hours[1], first, last])
    : [];
  // unknown enrollment cannot be advertised as an empty section
  return { cells, lessons, taken: taken ?? 0, seats: taken == null ? 0 : seats ?? 0 };
}

export function mostCommon(values: string[]): string {
  const counts = new Map<string, number>();
  for (const value of values) counts.set(value, (counts.get(value) ?? 0) + 1);
  return [...counts].sort((a, b) => b[1] - a[1])[0][0];
}

function compareLessons(a: Lesson, b: Lesson): number {
  return a[0] - b[0] || a[1] - b[1] || a[2] - b[2] || a[3].localeCompare(b[3]) || a[4].localeCompare(b[4]);
}

export function sheetOf(
  sheet: string[][],
  wanted: readonly string[],
  report?: (counts: ReadCounts) => void,
): Sheet {
  // the registrar mixes in spaces that do not break
  const rows = sheet.map((row) => Array.from(row, (cell) => (cell ?? '').replace(/\s+/g, ' ').trim()));
  const headerAt = rows.findIndex((row) => wanted.every((name) => row.includes(name)));
  if (headerAt < 0) throw new Error('timetable has other columns');
  const madeAt = rows.slice(0, headerAt).flat().find((cell) => /^\d{4}-\d\d-\d\d \d\d:\d\d/.test(cell));
  if (!madeAt) throw new Error('timetable has no date');
  const column = Object.fromEntries(rows[headerAt].map((name, index) => [name, index]));
  const counts: ReadCounts = {
    rows: 0, invalidRows: 0, invalidTime: 0, invalidDays: 0, invalidEnrolled: 0, invalidCapacity: 0,
  };
  // blank lines and the registrar's footer must not dilute the error rate
  const fields = [...wantedColumns, 'S/T', 'Enr', 'Cap'];
  const data = rows.slice(headerAt + 1)
    .filter((row) => fields.some((name) => row[column[name]]))
    .map((row) => readRow(row, column, counts));
  report?.(counts);
  if (counts.invalidRows * 100 > counts.rows * maxInvalidPercent) {
    throw new Error('timetable has too many invalid rows');
  }
  return {
    column,
    rows: data,
    // the registrar writes the time of astana
    madeAt: `${madeAt.slice(0, 16).replace(' ', 'T')}:00+05:00`,
  };
}

// course names, teachers and head counts are left behind here
export function readTimetable(id: string, sheet: string[][] | Sheet): Timetable {
  const { column, rows, madeAt } = Array.isArray(sheet) ? sheetOf(sheet, wantedColumns) : sheet;
  const rooms = new Map<string, Room>();
  for (const { cells, lessons } of rows) {
    const place = placeOf(cells[column.Room] ?? '');
    if (!place) continue;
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
