// writes what a course asks for and who registers first, needs pdftotext of poppler
const { execFileSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');

const site = 'https://registrar.nu.edu.kz/registrar_downloads/json?method=printDocument&name=course_requirements';
const assets = path.join(__dirname, '../../assets/schedule');
const pauseMs = 10_000;
const minCourses = 100;
// headings between the rows count as lost
const minMatchedShare = 0.97;

// left edges of the columns in points
const edges = [45, 58, 88, 185, 215, 249, 367, 409, 467, 606, 690, 741];
const [NUMBER, ABBR, , , , PRE, CO, ANTI, FIRST, SECOND, THIRD, FOURTH] = edges.keys();
const told = [PRE, CO, ANTI, FIRST, SECOND, THIRD, FOURTH];
const lineStep = 7.2;
const centreSlack = 2;

const plain = (text) =>
  text.replace(/&amp;/g, '&').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&#39;|&apos;/g, "'");

function wordsOf(page) {
  const pattern = /<word xMin="([\d.]+)" yMin="([\d.]+)" xMax="[\d.]+" yMax="([\d.]+)">([^<]*)<\/word>/g;
  return [...page.matchAll(pattern)].map(([, x, top, bottom, text]) => ({
    x: Number(x),
    y: (Number(top) + Number(bottom)) / 2,
    text: plain(text),
  }));
}

// the lines of one cell stand close, and its middle is that of the row
function cellsOf(words) {
  const cells = [];
  for (const [column, left] of edges.entries()) {
    const right = edges[column + 1] ?? Infinity;
    const own = words.filter(({ x }) => x >= left && x < right).sort((a, b) => a.y - b.y || a.x - b.x);
    let cell = null;
    for (const word of own) {
      if (!cell || word.y - cell.bottom > lineStep) cells.push((cell = { column, top: word.y, words: [] }));
      cell.bottom = word.y;
      cell.words.push(word.text);
    }
  }
  return cells.map(({ column, top, bottom, words: texts }) => ({ column, y: (top + bottom) / 2, text: texts.join(' ') }));
}

function readPage(page) {
  const cells = cellsOf(wordsOf(page));
  const rows = cells.filter(({ column, text }) => column === NUMBER && /^\d+$/.test(text)).map(({ y }) => ({ y, cells: {} }));
  let lost = 0;
  for (const { column, y, text } of cells) {
    const row = rows.find((one) => Math.abs(one.y - y) <= centreSlack);
    if (row) row.cells[column] = text;
    else if (told.includes(column) && rows.length > 0 && y > rows[0].y) lost += text.length;
  }
  return { rows, lost };
}

// the registrar writes its own number behind every course
const tidy = (text = '') => text.replace(/ \(\d{1,5}\)/g, '').replace(/\s+/g, ' ').trim();

function readRequirements(html) {
  const courses = {};
  let lost = 0;
  let kept = 0;
  for (const page of html.split('<page ').slice(1)) {
    const read = readPage(page);
    lost += read.lost;
    for (const { cells } of read.rows) {
      const code = tidy(cells[ABBR]);
      const facts = told.map((column) => tidy(cells[column]));
      kept += facts.join('').length;
      if (code && facts.some(Boolean)) courses[code] = facts;
    }
  }
  if (Object.keys(courses).length < minCourses) throw new Error('requirements have too few courses');
  if (kept / (kept + lost) < minMatchedShare) throw new Error(`requirements lost ${lost} of ${kept + lost} letters`);
  return courses;
}

async function download(id) {
  const response = await fetch(`${site}&termid=${id}`, { signal: AbortSignal.timeout(60_000) });
  const body = Buffer.from(await response.arrayBuffer());
  if (!response.ok || body.toString('latin1', 0, 5) !== '%PDF-') throw new Error(`no requirements for term ${id}`);
  return body;
}

async function main() {
  const { terms } = JSON.parse(fs.readFileSync(path.join(assets, 'classes.json'), 'utf8'));
  const folder = fs.mkdtempSync(path.join(os.tmpdir(), 'requirements-'));
  const read = {};
  for (const [index, { id }] of terms.entries()) {
    if (index > 0) await new Promise((resolve) => setTimeout(resolve, pauseMs));
    const file = path.join(folder, `${id}.pdf`);
    fs.writeFileSync(file, process.argv[2] ? fs.readFileSync(process.argv[2]) : await download(id));
    const html = execFileSync('pdftotext', ['-bbox', file, '-'], { encoding: 'utf8', maxBuffer: 256 * 1024 * 1024 });
    read[id] = readRequirements(html);
    console.log(`${id}: ${Object.keys(read[id]).length} courses`);
  }
  fs.rmSync(folder, { recursive: true });
  fs.writeFileSync(path.join(assets, 'requirements.json'), `${JSON.stringify({ version: 1, terms: read })}\n`);
}

module.exports = { readRequirements };

if (require.main === module) {
  main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
  });
}
