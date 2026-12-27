// a few characters of the app at the foot of the page, others on every visit.
// only the ones on show are loaded, two of a kind never stand together
const kinds = 92;
const variants = 4;
const crowd = document.querySelector('.crowd');
const isCalm = matchMedia('(prefers-reduced-motion: reduce)').matches;
const width = innerWidth > 720 ? 148 : 112;
const room = Math.min(8, Math.floor(innerWidth / width));
const random = (limit) => Math.floor(Math.random() * limit);

const shown = new Set();
while (shown.size < room) shown.add(random(kinds));
for (const kind of shown) {
  const number = random(variants) * kinds + kind;
  const image = new Image(168, 140);
  image.alt = '';
  image.src = `/NUmer/characters/${number}${isCalm ? '-still' : ''}.svg`;
  crowd.append(image);
}
