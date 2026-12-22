// writes the copy of the timetable that ships with the app, run after npm run build
const fs = require('fs');
const path = require('path');
const { planClasses, readCampus, registrar } = require('../lib/rooms/sync');

const assets = path.join(__dirname, '../../assets');

function write(name, schedule) {
  const target = path.join(assets, name);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, `${JSON.stringify(schedule)}\n`);
}

async function main() {
  const now = Date.now();
  const { rooms, classes } = await readCampus(registrar, now);
  const target = path.join(assets, 'schedule/classes.json');
  const previous = fs.existsSync(target) ? JSON.parse(fs.readFileSync(target, 'utf8')) : undefined;
  const next = planClasses(classes, previous, now);
  if (rooms.terms.length > 0) write('rooms/schedule.json', rooms);
  else console.log('No current or coming room term. Kept the room snapshot.');
  write('schedule/classes.json', next);
  const counts = next.terms.map(({ id, courses }) => `${id}: ${courses.length}`).join(', ');
  console.log(`${next.madeAt}, courses by term ${counts}`);
}

main().catch((error) => {
  console.error(error.message, error.cause ?? "");
  process.exitCode = 1;
});
