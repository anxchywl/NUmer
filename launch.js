// the launch of the app: water rises over the letter, frees its dot and leaves upwards
(() => {
  const root = document.documentElement;
  if (!root.classList.contains('launching')) return;
  const { shape, smooth } = NumerMark;
  const accent = '#2f46ff';
  const mark = getComputedStyle(root).getPropertyValue('--mark').trim();
  const rise = 1.25;
  const settled = 0.85;
  const exit = 0.62;
  const canvas = document.createElement('canvas');
  canvas.className = 'launch';
  canvas.setAttribute('aria-hidden', 'true');
  document.body.append(canvas);
  const ctx = canvas.getContext('2d');
  let width, height;
  const measure = () => {
    const ratio = Math.min(2, devicePixelRatio || 1);
    width = innerWidth;
    height = innerHeight;
    canvas.width = width * ratio;
    canvas.height = height * ratio;
    ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
  };
  measure();
  addEventListener('resize', measure);

  let isReady = false;
  const picture = document.querySelector('.hero .screen img');
  const loaded = picture ? picture.decode().catch(() => {}) : Promise.resolve();
  Promise.race([loaded, new Promise((done) => setTimeout(done, 2500))]).then(() => (isReady = true));

  const size = Math.min(96, innerWidth * 0.22);
  const free = shape(0.71, 0.0125);
  const letter = (lines, y, scale) => {
    ctx.beginPath();
    for (const line of lines) {
      line.forEach(([u, v], i) => ctx[i ? 'lineTo' : 'moveTo'](u * scale, v * scale + y));
      ctx.closePath();
    }
    ctx.fill();
  };
  const surface = (edge, level, a, phase) => {
    const side = width / 2 + 8;
    ctx.beginPath();
    ctx.moveTo(-side, edge);
    for (let x = -side; x < side + 8; x += 8) {
      ctx.lineTo(x, level + a * Math.sin(x * 0.011 + phase) + a * 0.35 * Math.sin(x * 0.023 - phase));
    }
    ctx.lineTo(side, edge);
    ctx.closePath();
  };

  let t = 0, waited = 0, left = 0, last;
  const frame = (now) => {
    const dt = Math.min(0.05, last === undefined ? 0 : (now - last) / 1000);
    last = now;
    if (t < settled) t = Math.min(settled, t + (dt * settled) / rise);
    else if (!isReady) waited += dt;
    else {
      if (left === 0) root.classList.replace('launching', 'arriving');
      left += dt;
    }
    if (left >= exit) {
      canvas.remove();
      removeEventListener('resize', measure);
      root.classList.remove('arriving');
      return;
    }
    const half = height / 2;
    const drain = smooth(0, exit, left);
    const gone = drain * (height + 130);
    const breath = (1 - Math.cos((2 * Math.PI * waited) / 3)) / 2;
    const isMoving = t > 0.24 && t < 0.7;
    const dip = isMoving ? Math.sin((Math.PI * (t - 0.24)) / 0.46) : 0;
    const lines = isMoving ? shape(0.71 - 0.21 * dip) : free;
    const float = 12 * Math.sin(Math.PI * smooth(0.22, 0.8, t));
    const y = -gone - float - 3 * breath;
    const scale = size * (1 + 0.024 * breath);
    const start = Math.max(0, 1 - t / 0.27);
    const level = 85 + (half - 47) * start ** 3 - 172 * smooth(0.15, 0.575, t) - (half - 44) * smooth(0.48, 0.745, t);
    const swell = 25 * Math.sin(Math.PI * Math.min(1, t / 0.66));
    const phase = t * 6 + left * 8;

    ctx.clearRect(0, 0, width, height);
    ctx.save();
    ctx.translate(width / 2, half);
    if (left === 0) {
      ctx.fillStyle = mark;
      letter(lines, y, scale);
      surface(half + 8, level, swell, phase);
    } else {
      surface(-half - 8, half + 60 - gone, 34 * Math.sin(Math.PI * drain), phase);
    }
    ctx.fillStyle = accent;
    ctx.fill();
    ctx.clip();
    ctx.fillStyle = '#fff';
    letter(lines, y, scale);
    ctx.restore();
    requestAnimationFrame(frame);
  };
  requestAnimationFrame(frame);
})();
