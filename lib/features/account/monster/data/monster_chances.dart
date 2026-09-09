// out of a hundred, for those without a type of their own
const itemChances = {
  ...{19: 26, 1: 8, 4: 7, 2: 6, 6: 6, 14: 6, 8: 5, 0: 4, 3: 4, 5: 4, 21: 4},
  ...{22: 4, 18: 3, 20: 3, 23: 3, 10: 2, 11: 2, 13: 2, 12: 1},
};
const hatChances = {
  ...{19: 57, 0: 5, 1: 3, 2: 4, 3: 2, 4: 2, 5: 3, 6: 3, 7: 3, 8: 2, 9: 2},
  ...{10: 3, 11: 1, 12: 2, 13: 2, 14: 2, 15: 3, 16: 1},
};

// what happens to them, most just stand there
const themeChances = {
  ...{'plain': 53, 'sign': 7, 'legend': 6, 'police': 5, 'mood': 5},
  ...{'winter': 4, 'papers': 2, 'shower': 4, 'subculture': 6},
  ...{'asleep': 4, 'desk': 4},
};
// a microphone, a brush to sing into, or empty hands
const showerItems = [28, 24, 28, 19];
const winterItems = [25, 26, 27, 25, 1, 19];

T pickBy<T>(Map<T, int> chances, int roll) {
  var rest = roll;
  for (final MapEntry(:key, :value) in chances.entries) {
    if (rest < value) return key;
    rest -= value;
  }
  return chances.keys.first;
}
