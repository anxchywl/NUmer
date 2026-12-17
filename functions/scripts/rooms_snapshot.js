// writes the copy of the timetable that ships with the app, run after npm run build
const fs = require('fs');
const path = require('path');
const { readCampus, registrar } = require('../lib/rooms/sync');

const assets = path.join(__dirname, '../../assets');

function write(name, schedule) {
  const target = path.join(assets, name);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, `${JSON.stringify(schedule)}\n`);
}

async function main() {
  const { rooms, classes } = await readCampus(registrar, Date.now());
  if (rooms.terms.length === 0) throw new Error('no current or coming term');
  write('rooms/schedule.json', rooms);
  write('schedule/classes.json', classes);
  const counts = classes.terms.map(({ id, courses }) => `${id}: ${courses.length}`).join(', ');
  console.log(`${classes.madeAt}, courses by term ${counts}`);
}

main().catch((error) => {
  console.error(error.message, error.cause ?? "");
  process.exitCode = 1;
});
