import 'dart:math';

// the artboard the picture was drawn on, positions are relative to its centre
const boardWidth = 390.0;
const boardHeight = 844.0;
const boardCentreX = 195.0;
const boardCentreY = 400.0;

// how tightly the arms wind
const twist = 2.35;

double lerp(double a, double b, double k) => a + (b - a) * k;

double seg(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);

double sine(double k) => 0.5 - cos(pi * k) / 2;

double inOut(double k) => k < 0.5 ? 4 * k * k * k : 1 - pow(2 - 2 * k, 3) / 2;

double smooth(double from, double to, double v) {
  final k = seg(v, from, to);
  return k * k * (3 - 2 * k);
}

double armPhase(double radius) => twist * log(radius / 14 + 0.25);

const _go = 1.55;
const _inside = 3.15;
const _travel = 1540.0;

// distance to the galaxy: a slow drift, then faster, then the brakes inside
double cameraAt(double t) {
  if (t < _inside) {
    final drift = exp(lerp(log(2700), log(1500), sine(seg(t, 0, 3.2))));
    return drift - _travel * pow(seg(t, _go, _inside), 3);
  }
  const speed = _travel * 3 / (_inside - _go);
  return -40 - speed * 0.4 * (1 - exp(-(t - _inside) / 0.4));
}

double divingIn(double t) => pow(seg(t, _go, _inside), 3).toDouble();
