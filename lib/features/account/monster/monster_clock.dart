import 'monster_markup.dart';

const _ease = '.45 0 .3 1';

// everything that belongs to one action runs on one clock
class MonsterClock {
  const MonsterClock({required this.period, required this.phase});

  final double period;
  final double phase;

  String values(
    String attribute,
    List<num> times,
    List<String> values, {
    String ease = _ease,
  }) => _tag('animate attributeName="$attribute"', times, values, ease);

  String transform(
    String type,
    List<num> times,
    List<String> values, {
    String ease = _ease,
  }) => _tag(
    'animateTransform type="$type" attributeName="transform"',
    times,
    values,
    ease,
  );

  // there between the two moments, or gone between them
  String visible(num from, num to, {required bool isInside}) => _tag(
    'animate attributeName="opacity"',
    [0, from, to],
    isInside ? const ['0', '1', '0'] : const ['1', '0', '1'],
    null,
  );

  String _tag(String head, List<num> times, List<String> values, String? ease) {
    final mode = ease == null
        ? 'calcMode="discrete"'
        : 'calcMode="spline" '
              'keySplines="${List.filled(times.length - 1, ease).join(';')}"';
    return '<$head dur="${n(period)}s" begin="-${n(phase)}s" '
        'repeatCount="indefinite" keyTimes="${times.map(n).join(';')}" '
        'values="${values.join(';')}" $mode/>';
  }
}

// a small action that repeats by itself
String loop(String type, String values, num seconds, [num phase = 0]) {
  final begin = phase == 0 ? '' : ' begin="-${n(phase)}s"';
  return '<animateTransform attributeName="transform" type="$type" '
      'values="$values" dur="${n(seconds)}s"$begin '
      'repeatCount="indefinite"/>';
}
