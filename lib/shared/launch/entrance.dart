import 'package:flutter/widgets.dart';

enum EntrancePhase { waiting, playing, done }

@immutable
class Entrance {
  const Entrance(this.phase, {this.firstRun = false, this.reduced = false});

  final EntrancePhase phase;
  final bool firstRun;
  final bool reduced;

  @override
  bool operator ==(Object other) =>
      other is Entrance &&
      other.phase == phase &&
      other.firstRun == firstRun &&
      other.reduced == reduced;

  @override
  int get hashCode => Object.hash(phase, firstRun, reduced);
}

// tells the first page when the launch picture hands over to it
class EntranceController extends ValueNotifier<Entrance> {
  EntranceController([super.value = const Entrance(EntrancePhase.done)]);

  final _pieces = <Object, RRect? Function()>{};
  bool _firstRunPending = false;

  bool get hasPieces => _pieces.isNotEmpty;

  // only outlines already laid out, in the order their pieces were added
  List<RRect> outlines() => [for (final outline in _pieces.values) ?outline()];

  void addPiece(Object owner, RRect? Function() outline) =>
      _pieces[owner] = outline;

  void removePiece(Object owner) => _pieces.remove(owner);

  // the caller that gets true owns what follows a first run, such as a tour
  bool takeFirstRun() {
    if (value.phase != EntrancePhase.done || !_firstRunPending) return false;
    _firstRunPending = false;
    return true;
  }

  @override
  set value(Entrance next) {
    if (next.phase == EntrancePhase.waiting) _firstRunPending = false;
    if (next.phase == EntrancePhase.playing) _firstRunPending = next.firstRun;
    super.value = next;
  }
}

class EntranceScope extends InheritedNotifier<EntranceController> {
  const EntranceScope({
    super.key,
    required EntranceController controller,
    required super.child,
  }) : super(notifier: controller);

  static EntranceController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EntranceScope>()?.notifier;
}
