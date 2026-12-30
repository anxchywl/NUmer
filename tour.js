const isStill = matchMedia('(prefers-reduced-motion: reduce)').matches;
const isDark = matchMedia('(prefers-color-scheme: dark)');
const isNarrow = matchMedia('(max-width: 800px)');

// one filmed part of the app, a picture of its first moment lies under the film
class Clip {
  constructor(box) {
    this.box = box;
    this.film = box.querySelector('video');
    this.isWanted = false;
    this.film.addEventListener('playing', () => box.classList.add('live'));
    this.film.addEventListener('timeupdate', () => this.onTime?.(this.film.currentTime));
    this.film.addEventListener('ended', () => {
      if (!this.onEnd?.()) this.again();
    });
  }

  load() {
    const wanted = `/NUmer/clips/${this.box.dataset.clip}_${isDark.matches ? 'dark' : 'light'}.mp4`;
    if (isStill || this.film.getAttribute('src') === wanted) return;
    this.film.preload = 'auto';
    this.film.src = wanted;
  }

  play(isWanted) {
    if (isWanted === this.isWanted) return;
    this.isWanted = isWanted;
    clearTimeout(this.pause);
    if (isStill) return;
    if (!isWanted) {
      this.film.pause();
      return;
    }
    this.load();
    this.film.play().catch(() => {});
  }

  // fades back to the first moment instead of jumping there
  again() {
    this.box.classList.remove('live');
    this.pause = setTimeout(() => {
      this.film.currentTime = 0;
      if (this.isWanted) this.film.play().catch(() => {});
    }, 420);
  }

  rewind() {
    clearTimeout(this.pause);
    this.box.classList.remove('live');
    if (this.film.src) this.film.currentTime = 0;
    this.onTime?.(0);
  }

  seek(time) {
    clearTimeout(this.pause);
    this.film.currentTime = time;
    this.onTime?.(time);
    if (this.isWanted) this.film.play().catch(() => {});
  }
}

const hero = new Clip(document.querySelector('.hero .clip'));
const tour = document.querySelector('.tour');
const list = tour.querySelector('.parts');
const stage = tour.querySelector('.stage .screen');
const dots = tour.querySelector('.dots');
document.documentElement.classList.toggle('still', isStill);

const parts = [...list.children].map((box, index) => {
  const clip = new Clip(box.querySelector('.clip'));
  const steps = [...box.querySelectorAll('.steps button')];
  const dot = document.createElement('button');
  dot.type = 'button';
  dot.ariaLabel = box.querySelector('h2').textContent;
  dots.append(dot);
  const part = { box, clip, steps, dot, home: clip.box.parentElement };
  dot.addEventListener('click', () => {
    hasTouched = true;
    slideTo(index);
  });
  steps.forEach((step) =>
    step.addEventListener('click', () => {
      if (shown !== index) box.scrollIntoView({ behavior: isStill ? 'auto' : 'smooth', block: 'center' });
      show(index);
      clip.seek(Number(step.dataset.at));
    }),
  );
  clip.onTime = (time) => {
    const now = steps.findLastIndex((step) => Number(step.dataset.at) <= time + 0.05);
    steps.forEach((step, i) => step.classList.toggle('on', i === now));
    dot.style.setProperty('--done', clip.film.duration ? time / clip.film.duration : 0);
  };
  // the next part follows by itself until someone takes over
  clip.onEnd = () => {
    if (!isNarrow.matches || hasTouched || index === parts.length - 1) return false;
    slideTo(index + 1);
    return true;
  };
  clip.onTime(0);
  return part;
});

let shown = -1;
let isSeen = false;
let hasTouched = false;

const show = (index) => {
  if (index === shown) return;
  shown = index;
  tour.classList.toggle('turned', index % 2 === 1);
  parts.forEach((part, i) => {
    const isOn = i === index;
    part.box.classList.toggle('on', isOn);
    part.clip.box.classList.toggle('on', isOn);
    part.dot.classList.toggle('on', isOn);
    if (isOn) part.clip.rewind();
    part.clip.play(isOn && isSeen);
  });
  if (isSeen) parts[index + 1]?.clip.load();
};

const slideTo = (index) => {
  const { box } = parts[index];
  list.scrollTo({
    left: box.offsetLeft - (list.clientWidth - box.offsetWidth) / 2,
    behavior: isStill ? 'auto' : 'smooth',
  });
};

// one phone beside the words, or one in every slide
const place = () => {
  parts.forEach((part) => (isNarrow.matches ? part.home : stage).append(part.clip.box));
  const now = Math.max(shown, 0);
  shown = -1;
  parts.forEach((part) => part.clip.play(false));
  show(now);
};
isNarrow.addEventListener('change', place);
isDark.addEventListener('change', () => {
  for (const clip of [hero, ...parts.map((part) => part.clip)]) {
    const wasWanted = clip.isWanted;
    clip.play(false);
    clip.box.classList.remove('live');
    clip.film.removeAttribute('src');
    clip.play(wasWanted);
  }
});

// reading down on a wide page
const reader = new IntersectionObserver(
  (entries) => {
    if (isNarrow.matches) return;
    entries.forEach((e) => e.isIntersecting && show(parts.findIndex((part) => part.box === e.target)));
  },
  { rootMargin: '-50% 0px -50% 0px' },
);
parts.forEach((part) => reader.observe(part.box));

// swiping on a narrow one
list.addEventListener(
  'scroll',
  () => {
    if (!isNarrow.matches) return;
    const middle = list.scrollLeft + list.clientWidth / 2;
    const away = parts.map(({ box }) => Math.abs(box.offsetLeft + box.offsetWidth / 2 - middle));
    show(away.indexOf(Math.min(...away)));
  },
  { passive: true },
);
for (const touch of ['pointerdown', 'wheel', 'touchstart']) {
  list.addEventListener(touch, () => (hasTouched = true), { passive: true });
}

place();
new IntersectionObserver(
  ([entry]) => {
    isSeen = entry.isIntersecting;
    parts[shown].clip.play(isSeen);
    if (isSeen) parts[shown + 1]?.clip.load();
  },
  { rootMargin: '-25% 0px -25% 0px' },
).observe(tour);

// the first film waits until the launch has left
const root = document.documentElement;
const startHero = () =>
  new IntersectionObserver(([entry]) => hero.play(entry.isIntersecting), { threshold: 0.2 }).observe(hero.box);
const isBusy = () => root.classList.contains('launching') || root.classList.contains('arriving');
if (isBusy()) {
  hero.load();
  new MutationObserver((_, watch) => {
    if (isBusy()) return;
    watch.disconnect();
    startHero();
  }).observe(root, { attributeFilter: ['class'] });
} else {
  startHero();
}

// the phones lean a little after the pointer
if (!isStill && matchMedia('(hover: hover)').matches) {
  addEventListener(
    'pointermove',
    ({ clientX, clientY }) => {
      root.style.setProperty('--x', (clientX / innerWidth - 0.5).toFixed(3));
      root.style.setProperty('--y', (clientY / innerHeight - 0.5).toFixed(3));
    },
    { passive: true },
  );
}
