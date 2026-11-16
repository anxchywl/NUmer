// writes the copy of the timetable that ships with the app, run after npm run build
const fs = require('fs');
const path = require('path');
const { readSchedule, registrar } = require('../lib/rooms/sync');

const target = path.join(__dirname, '../../assets/rooms/schedule.json');

async function main() {
  const schedule = await readSchedule(registrar, Date.now());
  if (schedule.terms.length === 0) throw new Error('no current or coming term');
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, `${JSON.stringify(schedule)}\n`);
  const rooms = schedule.terms.map((term) => `${term.id}: ${term.rooms.length}`).join(', ');
  console.log(`${schedule.madeAt}, rooms by term ${rooms}`);
}

main().catch((error) => {
  console.error(error.message, error.cause ?? "");
  process.exitCode = 1;
});
