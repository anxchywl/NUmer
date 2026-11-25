// reads the first sheet of the registrar's excel 97 file, which strict readers call corrupt
const signature = 'd0cf11e0a1b11ae1';
const headerSize = 512;
const maxListedFatSectors = 109;
const lastChainSector = 0xfffffffa;
const directoryEntrySize = 128;
const smallStreamLimit = 4096;

const record = { eof: 0x0a, continuation: 0x3c, strings: 0xfc, label: 0xfd, number: 0x203, start: 0x809 };

type SheetRecord = { type: number; data: Buffer };

function workbookStream(file: Buffer): Buffer {
  if (file.length < headerSize || file.toString('hex', 0, 8) !== signature) throw new Error('not an excel file');
  const size = 1 << file.readUInt16LE(30);
  const sector = (index: number) => file.subarray((index + 1) * size, (index + 2) * size);
  const fatSectors = file.readUInt32LE(44);
  if (fatSectors > maxListedFatSectors) throw new Error('excel file is too large');
  const fat = Buffer.concat(
    Array.from({ length: fatSectors }, (_, i) => sector(file.readUInt32LE(76 + i * 4))),
  );

  const chain = (first: number): Buffer => {
    const parts: Buffer[] = [];
    for (let at = first; at < lastChainSector; at = fat.readUInt32LE(at * 4)) {
      // a damaged file may point back at itself
      if (parts.length * 4 > fat.length) throw new Error('excel file has a loop');
      parts.push(sector(at));
    }
    return Buffer.concat(parts);
  };

  const directory = chain(file.readUInt32LE(48));
  for (let at = 0; at + directoryEntrySize <= directory.length; at += directoryEntrySize) {
    const nameLength = directory.readUInt16LE(at + 64);
    const name = directory.toString('utf16le', at, at + Math.max(0, nameLength - 2));
    if (name !== 'Workbook') continue;
    const length = directory.readUInt32LE(at + 120);
    if (length < smallStreamLimit) throw new Error('excel file is too small');
    return chain(directory.readUInt32LE(at + 116)).subarray(0, length);
  }
  throw new Error('excel file has no workbook');
}

function records(stream: Buffer): SheetRecord[] {
  const found: SheetRecord[] = [];
  for (let at = 0; at + 4 <= stream.length; ) {
    const length = stream.readUInt16LE(at + 2);
    found.push({ type: stream.readUInt16LE(at), data: stream.subarray(at + 4, at + 4 + length) });
    at += 4 + length;
  }
  return found;
}

// the shared strings run on through continuation records
class StringReader {
  private part = 0;
  private at = 8;

  constructor(private readonly parts: Buffer[]) {}

  private settle() {
    while (this.at >= this.parts[this.part].length) {
      this.at -= this.parts[this.part].length;
      this.part += 1;
      if (this.part >= this.parts.length) throw new Error('excel strings end early');
    }
  }

  private skip(bytes: number) {
    this.at += bytes;
  }

  next(): string {
    this.settle();
    const head = this.parts[this.part];
    const length = head.readUInt16LE(this.at);
    const flags = head.readUInt8(this.at + 2);
    this.at += 3;
    let extra = 0;
    if (flags & 8) {
      extra += head.readUInt16LE(this.at) * 4;
      this.at += 2;
    }
    if (flags & 4) {
      extra += head.readUInt32LE(this.at);
      this.at += 4;
    }
    const text = this.characters(length, (flags & 1) === 1);
    this.skip(extra);
    return text;
  }

  private characters(length: number, isWide: boolean): string {
    let text = '';
    let wide = isWide;
    while (text.length < length) {
      if (this.at >= this.parts[this.part].length) {
        this.settle();
        // a cut string says its width again
        wide = (this.parts[this.part].readUInt8(this.at) & 1) === 1;
        this.at += 1;
      }
      const data = this.parts[this.part];
      const width = wide ? 2 : 1;
      const count = Math.min(length - text.length, Math.floor((data.length - this.at) / width));
      if (count < 1) throw new Error('excel string is cut');
      text += data.toString(wide ? 'utf16le' : 'latin1', this.at, this.at + count * width);
      this.at += count * width;
    }
    return text;
  }
}

function sharedStrings(all: SheetRecord[]): string[] {
  const first = all.findIndex(({ type }) => type === record.strings);
  if (first < 0) return [];
  const parts = [all[first].data];
  for (let i = first + 1; all[i]?.type === record.continuation; i++) parts.push(all[i].data);
  const reader = new StringReader(parts);
  return Array.from({ length: parts[0].readUInt32LE(4) }, () => reader.next());
}

export function readFirstSheet(file: Buffer): string[][] {
  const all = records(workbookStream(file));
  const strings = sharedStrings(all);
  const start = all.findIndex(({ type }, i) => i > 0 && type === record.start);
  if (start < 0) throw new Error('excel file has no sheet');
  const rows: string[][] = [];
  const put = (data: Buffer, value: string) => {
    const row = (rows[data.readUInt16LE(0)] ??= []);
    row[data.readUInt16LE(2)] = value.trim();
  };
  for (const { type, data } of all.slice(start)) {
    if (type === record.eof) break;
    if (type === record.label) put(data, strings[data.readUInt32LE(6)] ?? '');
    if (type === record.number) put(data, String(data.readDoubleLE(6)));
  }
  return Array.from(rows, (row) => Array.from(row ?? [], (cell) => cell ?? ''));
}
