import { lessonsOf, mostCommon, sheetOf } from './timetable';

const wantedColumns = [
  'Course Abbr', 'S/T', 'Course Title', 'Start date', 'End date', 'Days', 'Time', 'Enr', 'Cap', 'Faculty', 'Room',
] as const;
const minCourses = 20;
const minKeptShare = 0.7;

// the first and last date stand only where they differ from the term
export type Meet = [day: number, from: number, to: number, room: string, first?: string, last?: string];
export type Section = [id: string, meets: Meet[], teachers: string, taken: number, seats: number];
export type Group = [kind: string, sections: Section[]];
export type Course = { code: string; title: string; groups: Group[] };
export type ClassTerm = { id: string; from: string; to: string; courses: Course[] };

function roomOf(cell: string): string {
  const name = cell.replace(/\s*- cap:\d+$/, '').trim();
  return /^tba$/i.test(name) ? '' : name;
}

const byNumber = (a: string, b: string) => a.localeCompare(b, 'en', { numeric: true });

// a section that repeats a row, as two cross-listed ones do, meets once
function meetsOf(found: Meet[]): Meet[] {
  const unique = new Map(found.map((meet) => [meet.join(), meet]));
  return [...unique.values()].sort((a, b) => a[0] - b[0] || a[1] - b[1] || a[3].localeCompare(b[3]));
}

export function readClasses(id: string, sheet: string[][]): ClassTerm {
  const { column, rows } = sheetOf(sheet, wantedColumns);
  const cell = (row: string[], name: (typeof wantedColumns)[number]) => row[column[name]] ?? '';
  const dated = rows.flatMap((row) => lessonsOf(row, column));
  if (dated.length === 0) throw new Error('timetable has no classes');
  const from = mostCommon(dated.map((lesson) => lesson[3]));
  const to = mostCommon(dated.map((lesson) => lesson[4]));

  const courses = new Map<string, { title: string; groups: Map<string, Map<string, Section>> }>();
  for (const row of rows) {
    const code = cell(row, 'Course Abbr');
    const section = cell(row, 'S/T');
    const kind = /^\d+(\D.*)$/.exec(section)?.[1];
    if (!code || !kind) continue;
    const course = courses.get(code) ?? { title: cell(row, 'Course Title'), groups: new Map() };
    courses.set(code, course);
    const group = course.groups.get(kind) ?? new Map<string, Section>();
    course.groups.set(kind, group);
    const room = roomOf(cell(row, 'Room'));
    const meets = lessonsOf(row, column).map(([day, start, end, first, last]): Meet =>
      first === from && last === to ? [day, start, end, room] : [day, start, end, room, first, last],
    );
    const known = group.get(section);
    const teachers = cell(row, 'Faculty');
    if (known) {
      known[1].push(...meets);
      if (!known[2].includes(teachers)) known[2] = [known[2], teachers].filter(Boolean).join(', ');
    } else {
      const count = (name: 'Enr' | 'Cap') => Number(cell(row, name)) || 0;
      group.set(section, [section, meets, teachers, count('Enr'), count('Cap')]);
    }
  }
  if (courses.size < minCourses) throw new Error(`timetable has only ${courses.size} courses`);
  return {
    id,
    from,
    to,
    courses: [...courses]
      .sort(([a], [b]) => byNumber(a, b))
      .map(([code, { title, groups }]) => ({
        code,
        title,
        groups: [...groups].map(([kind, sections]): Group => [
          kind,
          [...sections.values()]
            .sort(([a], [b]) => byNumber(a, b))
            .map(([name, meets, ...rest]): Section => [name, meetsOf(meets), ...rest]),
        ]),
      })),
  };
}

// half a file must not empty the schedules
export function lostClasses(before: ClassTerm | undefined, after: ClassTerm): boolean {
  if (!before) return false;
  const sections = (term: ClassTerm) =>
    term.courses.reduce((sum, { groups }) => sum + groups.reduce((all, [, list]) => all + list.length, 0), 0);
  return (
    after.courses.length < before.courses.length * minKeptShare ||
    sections(after) < sections(before) * minKeptShare
  );
}
