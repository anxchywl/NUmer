// a few characters of the app at the foot of the page, others on every visit
const count = 18;
const crowd = document.querySelector('.crowd');
const isCalm = matchMedia('(prefers-reduced-motion: reduce)').matches;
const width = innerWidth > 720 ? 148 : 112;
const room = Math.min(8, Math.floor(innerWidth / width));

const numbers = Array.from({ length: count }, (_, i) => i + 1);
for (let i = 0; i < room; i++) {
  const pick = i + Math.floor(Math.random() * (count - i));
  [numbers[i], numbers[pick]] = [numbers[pick], numbers[i]];
  const image = new Image(168, 140);
  image.alt = '';
  image.src = `/NUmer/characters/${numbers[i]}${isCalm ? '-still' : ''}.svg`;
  crowd.append(image);
}
