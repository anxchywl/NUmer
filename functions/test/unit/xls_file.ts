// writes the few parts of an excel 97 file the reader looks at
const sectorSize = 512;
const endOfChain = 0xfffffffe;

function record(type: number, data: Buffer): Buffer {
  const head = Buffer.alloc(4);
  head.writeUInt16LE(type, 0);
  head.writeUInt16LE(data.length, 2);
  return Buffer.concat([head, data]);
}

function text(value: string): Buffer {
  const wide = [...value].some((letter) => letter.charCodeAt(0) > 255);
  const head = Buffer.alloc(3);
  head.writeUInt16LE(value.length, 0);
  head.writeUInt8(wide ? 1 : 0, 2);
  return Buffer.concat([head, Buffer.from(value, wide ? 'utf16le' : 'latin1')]);
}

// cutAt splits the strings into two records inside a latin string
export function xlsFile(rows: string[][], cutAt?: number): Buffer {
  const strings = rows.flat();
  const count = Buffer.alloc(8);
  count.writeUInt32LE(strings.length, 0);
  count.writeUInt32LE(strings.length, 4);
  const shared = Buffer.concat([count, ...strings.map(text)]);
  const table =
    cutAt === undefined
      ? [record(0xfc, shared)]
      : [
          record(0xfc, shared.subarray(0, cutAt)),
          record(0x3c, Buffer.concat([Buffer.from([0]), shared.subarray(cutAt)])),
        ];
  let index = 0;
  const cells = rows.flatMap((row, r) =>
    row.map((_, c) => {
      const data = Buffer.alloc(10);
      data.writeUInt16LE(r, 0);
      data.writeUInt16LE(c, 2);
      data.writeUInt32LE(index++, 6);
      return record(0xfd, data);
    }),
  );
  const start = record(0x809, Buffer.alloc(16));
  const end = record(0x0a, Buffer.alloc(0));
  const body = Buffer.concat([start, ...table, end, start, ...cells, end]);
  const stream = Buffer.concat([body, Buffer.alloc(Math.max(0, 4096 - body.length))]);
  return wrap(stream);
}

function wrap(stream: Buffer): Buffer {
  const streamSectors = Math.ceil(stream.length / sectorSize);
  const fat = Buffer.alloc(sectorSize, 0xff);
  fat.writeUInt32LE(0xfffffffd, 0);
  fat.writeUInt32LE(endOfChain, 4);
  for (let i = 0; i < streamSectors; i++) {
    fat.writeUInt32LE(i === streamSectors - 1 ? endOfChain : i + 3, (i + 2) * 4);
  }
  const directory = Buffer.alloc(sectorSize);
  directory.write('Workbook', 0, 'utf16le');
  directory.writeUInt16LE(18, 64);
  directory.writeUInt32LE(2, 116);
  directory.writeUInt32LE(stream.length, 120);
  const header = Buffer.alloc(sectorSize);
  header.write('d0cf11e0a1b11ae1', 0, 'hex');
  header.writeUInt16LE(9, 30);
  header.writeUInt32LE(1, 44);
  header.writeUInt32LE(1, 48);
  header.writeUInt32LE(0, 76);
  const padded = Buffer.alloc(streamSectors * sectorSize);
  stream.copy(padded);
  return Buffer.concat([header, fat, directory, padded]);
}
