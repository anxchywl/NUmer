import 'package:piano_room_feature/piano_room_development.dart';
import 'package:piano_room_feature/piano_room_feature.dart';
import 'package:piano_room_feature/piano_room_remote.dart';

// the package's sample data behind the types the remote exposes, so no request is made
class SampleRemote implements PianoRoomRemote {
  SampleRemote({this.clock, this.clockFailure, this.clockGate});

  final DateTime Function()? clock;
  final Exception? clockFailure;
  final Future<void>? clockGate;
  final PianoRoomSample sample = PianoRoomSample();

  @override
  late final HttpPianoRoomRepository repository = _SampleRepository(
    sample,
    clockFailure,
    clockGate,
  );

  @override
  PianoRoomSession get session => sample.session;

  @override
  PianoRoomPolicy get policy => sample.policy;

  @override
  DateTime now() => clock?.call() ?? sample.instant;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SampleRepository implements HttpPianoRoomRepository {
  _SampleRepository(this._sample, this._clockFailure, this._clockGate);

  final PianoRoomSample _sample;
  final Exception? _clockFailure;
  final Future<void>? _clockGate;

  @override
  Future<void> synchronizeClock() async {
    await _clockGate;
    final failure = _clockFailure;
    if (failure != null) throw failure;
  }

  @override
  Future<PianoRoomWeek> loadWeek(DateTime monday) =>
      _sample.repository.loadWeek(monday);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
