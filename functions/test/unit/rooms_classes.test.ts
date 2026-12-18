import { lostClasses, readClasses } from '../../src/rooms/classes';

const header = ['Course Abbr', 'S/T', 'Course Title', 'Faculty', 'Start date', 'End date', 'Days', 'Time', 'Room', 'Enr', 'Cap'];

function row(code: string, section: string, days: string, time: string, room: string, to = '23-APR-27') {
  return [code, section, `${code} title`, 'Some Teacher', '11-JAN-27', to, days, time, room, '28', '30'];
}

const filler = Array.from({ length: 25 }, (_, i) =>
  row(`HST ${200 + i}`, '1L', 'M', '09:00 AM-09:50 AM', '8.305 - cap:30'),
);

// the teacher, the seats taken and all seats
const rest = ['Some Teacher', 28, 30];

const sheet = (...rows: string[][]) => [['2026-12-27 04:56:42'], header, ...rows, ...filler, []];
const courseOf = (rows: string[][], code: string) =>
  readClasses('826', rows).courses.find((course) => course.code === code);

describe('class timetable', () => {
  it('groups the sections of a course by kind', () => {
    const rows = sheet(
      row('PHYS 162', '1L', 'M W', '11:00 AM-11:50 AM', 'Orange Hall - cap:450'),
      row('PHYS 162', '10PLb', 'F', '12:00 PM-02:50 PM', '9.202 - cap:40'),
      row('PHYS 162', '2PLb', 'M', '12:00 PM-02:50 PM', '9.202 - cap:40'),
    );
    expect(courseOf(rows, 'PHYS 162')).toEqual({
      code: 'PHYS 162',
      title: 'PHYS 162 title',
      groups: [
        ['L', [['1L', [[1, 660, 710, 'Orange Hall'], [3, 660, 710, 'Orange Hall']], ...rest]]],
        ['PLb', [['2PLb', [[1, 720, 890, '9.202']], ...rest], ['10PLb', [[5, 720, 890, '9.202']], ...rest]]],
      ],
    });
  });

  it('joins the rows of one section and keeps one of two that repeat', () => {
    const online = row('CSCI 152', '3L', 'T', '12:00 PM-01:15 PM', 'online - cap:0');
    const rows = sheet(online, online, row('CSCI 152', '3L', 'R', '12:00 PM-01:15 PM', 'TBA - cap:0'));
    expect(courseOf(rows, 'CSCI 152')?.groups[0][1][0][1]).toEqual([
      [2, 720, 795, 'online'],
      [4, 720, 795, ''],
    ]);
  });

  it('names every teacher of a section and reads any kind of space', () => {
    const second = row('CSCI\u00a0152', '3L', 'R', '12:00 PM-01:15 PM', '7E.220 - cap:40');
    second[3] = 'Other  Teacher';
    const course = courseOf(sheet(row('CSCI 152', '3L', 'T', '12:00 PM-01:15 PM', '7E.220 - cap:40'), second), 'CSCI 152');
    expect(course?.groups[0][1]).toHaveLength(1);
    expect(course?.groups[0][1][0][2]).toBe('Some Teacher, Other Teacher');
  });

  it('keeps a section without hours and the dates of a short one', () => {
    const rows = sheet(
      row('MATH 162', '1L', '', 'Online/Distant', ''),
      row('MATH 162', '1R', 'M', '11:00 AM-11:50 AM', '7E.329 - cap:95', '01-MAR-27'),
    );
    expect(courseOf(rows, 'MATH 162')?.groups).toEqual([
      ['L', [['1L', [], ...rest]]],
      ['R', [['1R', [[1, 660, 710, '7E.329', '2027-01-11', '2027-03-01']], ...rest]]],
    ]);
  });

  it('leaves out rows without a section', () => {
    const term = readClasses('826', sheet(row('BIOL 1', '', 'M', '09:00 AM-09:50 AM', '')));
    expect(term.courses.map(({ code }) => code)).not.toContain('BIOL 1');
    expect([term.from, term.to]).toEqual(['2027-01-11', '2027-04-23']);
  });

  it('refuses other columns and a nearly empty file', () => {
    expect(() => readClasses('826', [['a']])).toThrow('other columns');
    expect(() => readClasses('826', [['2026-12-27 04:56:42'], header])).toThrow('no classes');
    expect(() => readClasses('826', [['2026-12-27 04:56:42'], header, filler[0]])).toThrow('only 1 courses');
  });

  it('notices when much of a term is gone', () => {
    const term = readClasses('826', sheet());
    expect(lostClasses(undefined, term)).toBe(false);
    expect(lostClasses(term, term)).toBe(false);
    expect(lostClasses(term, { ...term, courses: term.courses.slice(0, 10) })).toBe(true);
  });
});
