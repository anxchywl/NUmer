// the liquid letter of the app, the same shape as its icon.
// distances are in units of 0.54 times the icon width
const NumerMark = (() => {
  const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
  const smooth = (a, b, t) => {
    const u = clamp((t - a) / (b - a), 0, 1);
    return u * u * (3 - 2 * u);
  };
  const merge = (a, b, k) => {
    const h = Math.max(0, k - Math.abs(a - b));
    return Math.min(a, b) - (h * h) / (4 * k);
  };
  const body = (x, y) => {
    const l = x + 0.4;
    const r = x - 0.4;
    const left = Math.hypot(l, y - clamp(y, -0.4, 0.4)) - 0.1;
    const right = Math.hypot(r, y - clamp(y, 0, 0.4)) - 0.1;
    const p = clamp((x + y) / 2, -0.4, 0.4);
    let d = merge(merge(left, right, 0.1), Math.hypot(x - p, y - p) - 0.065, 0.36);
    d = merge(d, Math.hypot(l, y + 0.42) - 0.205, 0.22);
    d = merge(d, Math.hypot(r, y - 0.42) - 0.205, 0.22);
    return merge(d, Math.hypot(l, y - 0.44) - 0.158, 0.22);
  };

  // follows the edge of a shape, the inside stays on the same hand
  const trace = (sample, step, side, add) => {
    const at = (c, r) => sample((c - side) * step, (r - side) * step);
    const seen = new Set();
    for (let row = 1; row < side * 2; row++) {
      let inside = false;
      for (let col = 1; col < side * 2; col++) {
        const here = at(col, row) < 0;
        if (here && !inside && !seen.has(row * 4096 + col)) walk(col, row);
        inside = here;
      }
    }
    function walk(startX, startY) {
      let x = startX, y = startY, dx = -1, dy = 0;
      let a = at(x, y), b = at(x - 1, y);
      const points = [];
      do {
        if (dx === -1) seen.add(y * 4096 + x);
        const f = a / (a - b);
        points.push([(x - side + dx * f) * step, (y - side + dy * f) * step]);
        const nx = -dy, ny = dx;
        const c = at(x + nx, y + ny);
        if (c >= 0) {
          dx = nx; dy = ny; b = c;
          continue;
        }
        const d = at(x + dx + nx, y + dy + ny);
        x += nx; y += ny;
        if (d < 0) {
          x += dx; y += dy; dx = -nx; dy = -ny; a = d;
        } else {
          a = c; b = d;
        }
      } while (x !== startX || y !== startY || dx !== -1);
      add(points);
    }
  };

  // the dot is inside the letter at 0.5 and free of it at 0.71
  const shape = (t, step = 0.025) => {
    const grow = smooth(0.16, 0.535, t);
    const lift = smooth(0.35, 0.71, t);
    const inset = 0.055 * (1 - grow);
    const dropY = 0.17 - 0.62 * lift;
    const neck = 0.25 * (1 - lift) + 0.001;
    const lines = [];
    trace(
      (x, y) => merge(body(x, y) + inset, Math.hypot(x - 0.4, y - dropY) - 0.18 * grow, neck),
      step, Math.round(0.825 / step), (points) => lines.push(points));
    return lines;
  };
  return { shape, smooth };
})();
if (typeof module !== 'undefined') module.exports = NumerMark;
