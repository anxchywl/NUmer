const isCalm = matchMedia('(prefers-reduced-motion: reduce)').matches;

// the phone shows the part of the app that is being read
const parts = [...document.querySelectorAll('.part')];
const shots = [...document.querySelectorAll('.stage .screen > *')];
const show = (index) => {
  parts.forEach((part, i) => part.classList.toggle('on', i === index));
  shots.forEach((shot, i) => shot.classList.toggle('on', i === index));
};
const reader = new IntersectionObserver(
  (entries) => entries.forEach((e) => e.isIntersecting && show(parts.indexOf(e.target))),
  { rootMargin: '-50% 0px -50% 0px' },
);
parts.forEach((part) => reader.observe(part));

// the characters of the app float in the water, others on every visit
const kinds = 92;
const variants = 4;
const random = (limit) => Math.floor(Math.random() * limit);
const sea = document.querySelector('.sea');
const crowd = sea.querySelector('.crowd');
const room = Math.max(3, Math.min(7, Math.floor(innerWidth / 190)));
const chosen = new Set();
while (chosen.size < room) chosen.add(random(kinds));
const swimmers = [...chosen].map((kind) => {
  const image = new Image(168, 140);
  image.alt = '';
  image.src = `/NUmer/characters/${random(variants) * kinds + kind}${isCalm ? '-still' : ''}.svg`;
  crowd.append(image);
  const one = { image, jump: 0 };
  image.addEventListener('click', () => (one.jump = one.jump || 0.001));
  return one;
});

const [back, front] = sea.querySelectorAll('path');
const wave = (x, time, shift) =>
  13 * Math.sin(x * 0.0085 + time * 0.9 + shift) + 5 * Math.sin(x * 0.019 - time * 0.6 + shift);
const draw = (path, width, time, shift, level) => {
  let line = `M0 200V${level}`;
  for (let x = 0; x <= width + 16; x += 16) line += `L${x} ${(level + wave(x, time, shift)).toFixed(1)}`;
  path.setAttribute('d', `${line}V200Z`);
};
let isSeen = false;
let last = 0;
const float = (now) => {
  const time = now / 1000;
  const dt = Math.min(0.05, time - last);
  last = time;
  const width = sea.clientWidth;
  draw(back, width, time, 1.7, 118);
  draw(front, width, time, 0, 138);
  swimmers.forEach((one, i) => {
    const x = one.image.offsetLeft + one.image.offsetWidth / 2;
    const tilt = Math.atan((wave(x + 40, time, 0) - wave(x - 40, time, 0)) / 80) * 40;
    if (one.jump > 0) one.jump = one.jump + dt / 0.75 >= 1 ? 0 : one.jump + dt / 0.75;
    const hop = Math.sin(Math.PI * one.jump) * 54;
    const y = wave(x, time, 0) + 3 * Math.sin(time * 1.3 + i * 2) - hop;
    one.image.style.transform = `translateY(${y.toFixed(1)}px) rotate(${tilt.toFixed(1)}deg)`;
  });
  if (isSeen && !isCalm) requestAnimationFrame(float);
};
requestAnimationFrame(float);
if (isCalm) addEventListener('resize', () => requestAnimationFrame(float));
new IntersectionObserver(([entry]) => {
  if (entry.isIntersecting && !isSeen && !isCalm) requestAnimationFrame(float);
  isSeen = entry.isIntersecting;
}).observe(sea);
