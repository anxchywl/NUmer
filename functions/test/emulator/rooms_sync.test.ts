import { db } from '../../src/shared/admin';
import { RoomSchedule, RoomSource, syncRooms } from '../../src/rooms/sync';
import { xlsFile } from '../unit/xls_file';

const now = Date.UTC(2027, 0, 20, 6, 0);
const target = db.collection('roomSchedule').doc('current');
const classes = db.collection('classSchedule').doc('current');
const page = ['826', '825']
  .map((id) => `Course schedules for x <a href="?name=xls_school_schedule_by_term&amp;termid=${id}">`)
  .join('');

function file(count: number, last = '23-APR-27', time = '09:00 AM-09:50 AM', madeAt = '2027-01-20 11:00:00', nameless = 0): Buffer {
  const rooms = Array.from({ length: count }, (_, i) => [
    `MATH ${100 + i}`, i < nameless ? '1' : '1L', 'Mathematics', '11-JAN-27', last, 'M', time, `6.${600 + i} - cap:30`, 'A Teacher', '28', '30',
  ]);
  const blank = Array(10).fill('');
  return xlsFile([
    [madeAt, ...blank],
    ['Course Abbr', 'S/T', 'Course Title', 'Start date', 'End date', 'Days', 'Time', 'Room', 'Faculty', 'Enr', 'Cap'],
    ...rooms,
  ]);
}

function source(current: Buffer, old = file(30, '18-JAN-27')): RoomSource {
  return {
    page: async () => page,
    file: async (id) => (id === '826' ? current : old),
    pause: async () => undefined,
  };
}

async function stored(): Promise<RoomSchedule> {
  return JSON.parse((await target.get()).data()?.data);
}

describe('room schedule sync', () => {
  beforeEach(async () => {
    await target.delete();
    await classes.delete();
  });

  it('writes the terms that still run', async () => {
    expect(await syncRooms(db, source(file(30)), now)).toBe(true);
    const schedule = await stored();
    expect(schedule.terms.map((term) => term.id)).toEqual(['826']);
    expect(schedule.periods.length).toBeGreaterThan(0);
  });

  it('writes the courses beside the rooms', async () => {
    await syncRooms(db, source(file(30)), now);
    const { terms } = JSON.parse((await classes.get()).data()?.data);
    expect(terms).toHaveLength(1);
    expect(terms[0].courses[0]).toEqual({
      code: 'MATH 100',
      title: 'Mathematics',
      groups: [['L', [['1L', [[1, 540, 590, '6.600']], 'A Teacher', 28, 30]]]],
    });
  });

  it('only moves the time when nothing changed', async () => {
    await syncRooms(db, source(file(30)), now);
    expect(await syncRooms(db, source(file(30)), now + 1000)).toBe(false);
    expect((await target.get()).data()?.checkedAt.toMillis()).toBe(now + 1000);
  });

  it('writes a changed time', async () => {
    await syncRooms(db, source(file(30)), now);
    expect(await syncRooms(db, source(file(30, undefined, '10:00 AM-10:50 AM')), now)).toBe(true);
    const moved = (await stored()).terms[0].rooms.find((room) => room.name === '6.600');
    expect(moved?.lessons[0].slice(1, 3)).toEqual([600, 650]);
  });

  it('keeps the stored copy when a file is broken or half empty', async () => {
    await syncRooms(db, source(file(60)), now);
    const before = await stored();
    await expect(syncRooms(db, source(Buffer.from('<html>')), now)).rejects.toThrow('not an excel file');
    await expect(syncRooms(db, source(file(25)), now)).rejects.toThrow('lost too many');
    expect(await stored()).toEqual(before);
  });

  it('keeps a term that still runs when the page no longer names it', async () => {
    await syncRooms(db, source(file(30), file(30, '30-JAN-27')), now);
    const alone: RoomSource = { ...source(file(30)), page: async () => page.slice(0, page.indexOf('Course', 1)) };
    expect(await syncRooms(db, alone, now)).toBe(false);
    expect((await stored()).terms).toHaveLength(2);
    const later = Date.UTC(2027, 1, 5);
    await syncRooms(db, alone, later);
    expect((await stored()).terms.map((term) => term.id)).toEqual(['826']);
  });

  it('refuses a file older than the stored one', async () => {
    await syncRooms(db, source(file(30)), now);
    const older = file(30, undefined, undefined, '2027-01-19 11:00:00');
    await expect(syncRooms(db, source(older), now)).rejects.toThrow('older file');
  });

  it('keeps the rooms too when the courses are refused', async () => {
    await syncRooms(db, source(file(40)), now);
    const before = [await target.get(), await classes.get()].map((doc) => doc.data());
    // the hour moved, but half of the sections lost their kind
    const moved = file(40, undefined, '10:00 AM-10:50 AM', undefined, 20);
    await expect(syncRooms(db, source(moved), now + 1000)).rejects.toThrow('lost too many');
    expect([await target.get(), await classes.get()].map((doc) => doc.data())).toEqual(before);
  });

  it('refuses an older file of the second term', async () => {
    await syncRooms(db, source(file(30), file(30, '30-JAN-27')), now);
    const before = await stored();
    const newer = file(30, undefined, undefined, '2027-01-20 12:00:00');
    const older = file(30, '30-JAN-27', '10:00 AM-10:50 AM', '2027-01-10 11:00:00');
    await expect(syncRooms(db, source(newer, older), now)).rejects.toThrow('older file of term 825');
    expect(await stored()).toEqual(before);
  });

  it('keeps the term until its exams are over', async () => {
    await syncRooms(db, source(file(30)), now);
    await syncRooms(db, source(file(30)), Date.UTC(2027, 3, 27));
    const { terms } = JSON.parse((await classes.get()).data()?.data);
    expect(terms.map((term: { id: string }) => term.id)).toEqual(['826']);
    await syncRooms(db, source(file(30)), Date.UTC(2027, 4, 8));
    expect((await stored()).terms).toEqual([]);
  });
});
