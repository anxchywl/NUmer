const isCalm = matchMedia('(prefers-reduced-motion: reduce)').matches;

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
  // they have no legs, so a touch wobbles them where they float
  const one = { image, squash: 0, squashSpeed: 0, turn: 0, turnSpeed: 0 };
  const poke = (event, force) => {
    const box = image.getBoundingClientRect();
    const side = event.clientX < box.left + box.width / 2 ? 1 : -1;
    one.squashSpeed = -3.4 * force;
    one.turnSpeed = side * 130 * force;
  };
  image.addEventListener('click', (event) => poke(event, 1));
  image.addEventListener('pointerenter', (event) => event.pointerType === 'mouse' && poke(event, 0.3));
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
    one.squashSpeed += (-290 * one.squash - 6.5 * one.squashSpeed) * dt;
    one.squash += one.squashSpeed * dt;
    one.turnSpeed += (-190 * one.turn - 5 * one.turnSpeed) * dt;
    one.turn += one.turnSpeed * dt;
    const y = wave(x, time, 0) + 3 * Math.sin(time * 1.3 + i * 2);
    const turn = (tilt + one.turn).toFixed(1);
    const size = `${(1 - one.squash * 0.7).toFixed(3)}, ${(1 + one.squash).toFixed(3)}`;
    one.image.style.transform = `translateY(${y.toFixed(1)}px) rotate(${turn}deg) scale(${size})`;
  });
  if (isSeen && !isCalm) requestAnimationFrame(float);
};
requestAnimationFrame(float);
if (isCalm) addEventListener('resize', () => requestAnimationFrame(float));
new IntersectionObserver(([entry]) => {
  if (entry.isIntersecting && !isSeen && !isCalm) requestAnimationFrame(float);
  isSeen = entry.isIntersecting;
}).observe(sea);

// the store buttons lean a little towards the cursor
document.querySelectorAll('.stores a').forEach((button) => {
  const set = (name, value) => button.style.setProperty(name, value);
  const follow = (event) => {
    const x = event.offsetX / button.offsetWidth;
    const y = event.offsetY / button.offsetHeight;
    set('--at-x', `${x * 100}%`);
    set('--at-y', `${y * 100}%`);
    if (isCalm || event.pointerType !== 'mouse') return;
    set('--pull-x', `${(x - 0.5) * 8}px`);
    set('--pull-y', `${(y - 0.5) * 6}px`);
  };
  button.addEventListener('pointerdown', follow);
  button.addEventListener('pointermove', follow);
  button.addEventListener('pointerleave', () => {
    set('--pull-x', '0px');
    set('--pull-y', '0px');
  });
});

// once the hand lets go, the page goes on to the section it was heading for
const settle = {
  at: scrollY,
  isDown: true,
  isByHand: false,
  isHeld: false,
  timer: 0,
  stops() {
    const foot = document.documentElement.scrollHeight - innerHeight;
    const tour = document.querySelector('.tour');
    const top = (box) => box.getBoundingClientRect().top + scrollY;
    if (!matchMedia('(max-width: 800px)').matches) {
      const middles = [...document.querySelectorAll('.part')].map((part) => top(part) - (innerHeight - part.offsetHeight) / 2);
      return [0, ...middles, foot];
    }
    // a slide that does not fit is left to the reader
    if (tour.offsetHeight > innerHeight + 40) return [];
    return [0, top(tour) - (innerHeight - tour.offsetHeight), foot];
  },
  run() {
    if (!settle.isByHand || settle.isHeld) return;
    settle.isByHand = false;
    const stops = settle.stops();
    const next = stops.findIndex((stop) => stop > scrollY + 2);
    if (next < 1) return;
    const [before, after] = [stops[next - 1], stops[next]];
    const share = (scrollY - before) / (after - before);
    const goal = share > (settle.isDown ? 0.12 : 0.88) ? after : before;
    if (Math.abs(goal - scrollY) > 2) scrollTo({ top: goal, behavior: 'smooth' });
  },
};
if (!isCalm) {
  const take = () => {
    settle.isByHand = true;
    settle.wait();
  };
  const hold = (isHeld) => () => {
    settle.isHeld = isHeld;
    settle.wait();
  };
  settle.wait = () => {
    clearTimeout(settle.timer);
    settle.timer = setTimeout(settle.run, 'onscrollend' in window ? 600 : 160);
  };
  addEventListener('wheel', (event) => !event.ctrlKey && Math.abs(event.deltaY) > Math.abs(event.deltaX) && take(), { passive: true });
  addEventListener('touchmove', take, { passive: true });
  // Safari shows a pressed button only on a page that listens to touches
  addEventListener('touchstart', hold(true), { passive: true });
  addEventListener('touchend', hold(false), { passive: true });
  addEventListener('touchcancel', hold(false), { passive: true });
  const follow = () => {
    if (scrollY !== settle.at) settle.isDown = scrollY > settle.at;
    settle.at = scrollY;
    settle.wait();
  };
  addEventListener('scroll', follow, { passive: true });
  addEventListener('scrollend', settle.run);
}
