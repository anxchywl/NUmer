import type { Firestore } from 'firebase-admin/firestore';
import * as logger from 'firebase-functions/logger';
import { classSheetOf, readClasses } from '../../src/rooms/classes';
import { RoomSource, syncRooms } from '../../src/rooms/sync';
import { readTimetable } from '../../src/rooms/timetable';
import { xlsFile } from './xls_file';

jest.mock('firebase-functions/logger', () => ({ info: jest.fn() }));

const header = [
  'Course Abbr', 'S/T', 'Course Title', 'Faculty', 'Room', 'Start date', 'End date', 'Days', 'Time', 'Enr', 'Cap',
];
const valid = ['M W', '09:00 AM-10:50 AM', '12', '30'];
const clean = { invalidRows: 0, invalidTime: 0, invalidDays: 0, invalidEnrolled: 0, invalidCapacity: 0 };

function sheet(size: number, ...changes: string[][]) {
  const rows = Array.from({ length: size }, (_, i) => [
    `TEST ${100 + i}`, '1L', 'Private title', 'Private teacher', `6.${600 + i} - cap:30`,
    '11-JAN-27', '23-APR-27', ...(changes[i] ?? valid),
  ]);
  return [['2027-01-20 11:00:00'], header, ...rows, [], ['footer']];
}

describe('timetable validation', () => {
  it.each([
    '09:75 AM-11:00 AM', '00:30 AM-01:00 AM', '13:30 PM-02:00 PM', '09:00-10:00',
    '14:00-15:00', '09:00 AM-09:00 AM', '10:00 AM-09:00 AM', '09:00 AM-10:00 AM-extra',
    '12:00 AM-12:00 AM', '11:00 PM-12:01 AM',
  ])('rejects unreadable time %s', (time) => {
    const input = sheet(49, ['M', time, '1', '2']);
    expect(() => readTimetable('826', input)).toThrow('invalid rows');
    expect(() => readClasses('826', input)).toThrow('invalid rows');
  });

  it('never takes the T of Th for Tuesday, even below the limit', () => {
    const report = jest.fn();
    const parsed = classSheetOf(sheet(51, ['Th', valid[1], '1', '2']), report);
    expect(report).toHaveBeenCalledWith({ ...clean, rows: 51, invalidRows: 1, invalidDays: 1 });
    expect(readClasses('826', parsed).courses[0].groups[0][1][0][1]).toEqual([]);
    expect(readTimetable('826', parsed).term.rooms.find((room) => room.name === '6.600')?.lessons ?? []).toEqual([]);
  });

  it('accepts blank hours and numbers, a distance section, midnight and noon', () => {
    const report = jest.fn();
    const parsed = classSheetOf(sheet(30,
      [' ', '   ', '', ''], ['', 'Online/Distant', '0', '0'], ['U', '12:00 AM-12:00 PM', '0', '1'],
    ), report);
    expect(report).toHaveBeenCalledWith({ ...clean, rows: 30 });
    expect(parsed.rows[0]).toMatchObject({ lessons: [], taken: 0, seats: 0 });
    expect(parsed.rows[2].lessons[0].slice(0, 3)).toEqual([7, 0, 720]);
  });

  it.each([
    ['12:00 PM-01:15 PM', 720, 795],
    ['11:00 PM-12:00 AM', 1380, 1440],
  ] as const)('keeps %s in both schedules', (time, start, end) => {
    const report = jest.fn();
    const parsed = classSheetOf(sheet(30, ['F', time, '1', '2']), report);
    expect(report).toHaveBeenCalledWith({ ...clean, rows: 30 });
    expect(readClasses('826', parsed).courses[0].groups[0][1][0][1]).toEqual([[5, start, end, '6.600']]);
    expect(readTimetable('826', parsed).term.rooms.find((room) => room.name === '6.600')?.lessons)
      .toEqual([[5, start, end, '2027-01-11', '2027-04-23']]);
  });

  it('keeps both sections but counts their shared room slot once', () => {
    const input = sheet(30, ['M', valid[1], '12', '30']);
    const second = [...input[2]];
    second[1] = '2L';
    input.splice(3, 0, second);
    const report = jest.fn();
    const parsed = classSheetOf(input, report);
    expect(report).toHaveBeenCalledWith({ ...clean, rows: 31 });
    const sections = readClasses('826', parsed).courses[0].groups[0][1];
    const slot = [[1, 540, 650, '6.600']];
    expect(sections.map(([id, meets]) => [id, meets])).toEqual([['1L', slot], ['2L', slot]]);
    expect(readTimetable('826', parsed).term.rooms.find((room) => room.name === '6.600')?.lessons)
      .toEqual([[1, 540, 650, '2027-01-11', '2027-04-23']]);
  });

  it.each(['1.5', '-3', '2e2', '0x20', '28 people', '9007199254740993'])('rejects invalid counts %s', (text) => {
    expect(() => readClasses('826', sheet(49, ['M', valid[1], text, '30']))).toThrow('invalid rows');
    expect(() => readClasses('826', sheet(49, ['M', valid[1], '10', text]))).toThrow('invalid rows');
  });

  it('accepts exactly two percent and counts a damaged row only once', () => {
    const report = jest.fn();
    const parsed = classSheetOf(sheet(50, ['Th', '09:75', '1.5', '-4']), report);
    expect(report).toHaveBeenCalledWith({
      rows: 50, invalidRows: 1, invalidTime: 1, invalidDays: 1, invalidEnrolled: 1, invalidCapacity: 1,
    });
    expect(readClasses('826', parsed).courses[0].groups[0][1][0].slice(3)).toEqual([0, 0]);
  });

  it('reports each file without course data and rejects before starting a transaction', async () => {
    const source: RoomSource = {
      page: async () => ['826', '825'].map((id) => `Course schedules for xls_school_schedule_by_term&termid=${id}`).join(' '),
      file: async (id) => xlsFile(id === '826' ? sheet(50) : sheet(50, ['Th', valid[1], '1', '2'], ['M', valid[1], '1.2', '2'])),
      pause: async () => undefined,
    };
    const db = { doc: jest.fn(), runTransaction: jest.fn() };
    await expect(syncRooms(db as unknown as Firestore, source, Date.UTC(2027, 0, 20))).rejects.toThrow('invalid rows');
    expect(db.runTransaction).not.toHaveBeenCalled();
    expect(jest.mocked(logger.info).mock.calls).toEqual([
      ['timetable rows', { termId: '826', rows: 50, ...clean }],
      ['timetable rows', { termId: '825', rows: 50, ...clean, invalidRows: 2, invalidDays: 1, invalidEnrolled: 1 }],
    ]);
  });
});
