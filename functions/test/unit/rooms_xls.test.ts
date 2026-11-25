import { readFirstSheet } from '../../src/rooms/xls';
import { xlsFile } from './xls_file';

const rows = [
  ['Room', 'Аудитория'],
  ['2.105', 'latin'],
];

describe('excel reader', () => {
  it('reads latin and wide text by row and column', () => {
    expect(readFirstSheet(xlsFile(rows))).toEqual(rows);
  });

  it('joins a string cut between two records', () => {
    // two letters into the last string
    const end = xlsFile(rows).indexOf('latin') + 2 - 512 * 3 - 20 - 4;
    expect(readFirstSheet(xlsFile(rows, end))).toEqual(rows);
  });

  it('refuses a page, a short file and a chain that loops', () => {
    expect(() => readFirstSheet(Buffer.from('<html></html>'))).toThrow('not an excel file');
    const cut = xlsFile(rows);
    cut.writeUInt32LE(100, 512 * 2 + 120);
    expect(() => readFirstSheet(cut)).toThrow('too small');
    const loop = xlsFile(rows);
    loop.writeUInt32LE(2, 512 + 2 * 4);
    expect(() => readFirstSheet(loop)).toThrow('loop');
  });
});
