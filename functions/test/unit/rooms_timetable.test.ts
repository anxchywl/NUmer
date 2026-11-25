import { portalRooms } from '../../src/rooms/portal_rooms';
import { lostTooMuch, readTimetable, termIdsOf } from '../../src/rooms/timetable';

const header = ['School', 'Start date', 'End date', 'Days', 'Time', 'Faculty', 'Room'];

function row(room: string, days = 'M', time = '09:00 AM-09:50 AM', from = '11-JAN-27', to = '23-APR-27') {
  return ['SSH', from, to, days, time, 'Some Teacher', room];
}

const filler = Array.from({ length: 25 }, (_, i) => row(`6.${500 + i} - cap:30`));

function sheet(...rows: string[][]): string[][] {
  return [['Spring 2027'], ['2026-12-27 04:56:42'], header, ...rows, ...filler, [], ['registrar@nu.edu.kz']];
}

const roomOf = (rows: string[][], name: string) =>
  readTimetable('826', rows).term.rooms.find((room) => room.name === name);

describe('room timetable', () => {
  it('reads rooms, blocks, seats and lessons', () => {
    const rows = sheet(
      row('(C3) 1009 - cap:70', 'T', '12:00 PM-01:15 PM'),
      row('7E.125/1 - cap:36', 'R', '02:00 PM-05:00 PM'),
      row('NUSOM 328/329 - cap:20'),
      row('Green Hall - cap:231'),
    );
    expect(roomOf(rows, '(C3) 1009')).toEqual({
      name: '(C3) 1009',
      block: 'C3',
      seats: 70,
      portal: false,
      lessons: [[2, 720, 795, '2027-01-11', '2027-04-23']],
    });
    expect(roomOf(rows, '7E.125/1')).toMatchObject({ block: '7E', portal: true });
    expect(roomOf(rows, '7E.125/1')?.lessons[0].slice(0, 3)).toEqual([4, 840, 1020]);
    expect(roomOf(rows, 'NUSOM 328/329')?.block).toBe('NUSOM');
    expect(roomOf(rows, 'Green Hall')?.block).toBe('halls');
  });

  it('reads the date of the file and the usual dates of the term', () => {
    const { madeAt, term } = readTimetable('826', sheet(row('2.105 - cap:70', 'M', undefined, '04-JAN-27', '16-APR-27')));
    expect(madeAt).toBe('2026-12-27T04:56:00+05:00');
    expect([term.from, term.to]).toEqual(['2027-01-11', '2027-04-23']);
  });

  it('keeps one of two sections that share a room and splits several days', () => {
    const rows = sheet(row('2.105 - cap:70'), row('2.105 - cap:70'), row('2.105 - cap:70', 'W F'));
    expect(roomOf(rows, '2.105')?.lessons.map((lesson) => lesson[0])).toEqual([1, 3, 5]);
  });

  it('leaves out rows without a place or a time', () => {
    const rows = sheet(row('online - cap:10'), row('TBA - cap:0'), row(''), row('9.999 - cap:9', 'M', 'Online/Distant'));
    const names = readTimetable('826', rows).term.rooms.map((room) => room.name);
    expect(names.filter((name) => !name.startsWith('6.5') && !portalRooms.has(name))).toEqual([]);
  });

  it('names every room of the portal, also those without lessons', () => {
    const { rooms } = readTimetable('826', sheet()).term;
    expect(new Set(rooms.filter((room) => room.portal).map((room) => room.name))).toEqual(portalRooms);
    expect(rooms.find((room) => room.name === '2.137')).toMatchObject({ block: '2', seats: 0, lessons: [] });
  });

  it('keeps no teacher', () => {
    expect(JSON.stringify(readTimetable('826', sheet()))).not.toContain('Teacher');
  });

  it('refuses other columns, a file without a date and a nearly empty one', () => {
    expect(() => readTimetable('826', [['a'], ['b']])).toThrow('other columns');
    expect(() => readTimetable('826', [header, ...filler])).toThrow('no date');
    expect(() => readTimetable('826', [['2026-12-27 04:56:42'], header, ...filler.slice(0, 3)])).toThrow('only 3 rooms');
  });

  it('notices when much of a term is gone', () => {
    const { term } = readTimetable('826', sheet());
    expect(lostTooMuch(undefined, term)).toBe(false);
    expect(lostTooMuch(term, term)).toBe(false);
    expect(lostTooMuch(term, { ...term, rooms: term.rooms.slice(0, 40) })).toBe(true);
    const emptied = term.rooms.map((room, i) => (i % 2 ? room : { ...room, lessons: [] }));
    expect(lostTooMuch(term, { ...term, rooms: emptied })).toBe(true);
  });

  it('takes the whole term of every heading, not its schools', () => {
    const link = (id: string, school = '') =>
      `<a href="x?name=xls_school_schedule_by_term&amp;termid=${id}${school}">xls</a>`;
    const page = `Course schedules for</strong> Spring 2027 ${link('826')} ${link('826', '&amp;schoolid=9')} ${link('882')}
      Course schedules for Fall 2026 ${link('825')}`;
    expect(termIdsOf(page)).toEqual(['826', '825']);
    expect(termIdsOf('<html></html>')).toEqual([]);
  });
});
