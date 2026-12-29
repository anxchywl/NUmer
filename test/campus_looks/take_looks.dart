import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/tour/stage/sample_events.dart';
import 'package:numer_app/app/tour/stage/sample_market.dart';
import 'package:numer_app/app/tour/stage/sample_piano.dart';
import 'package:numer_app/app/tour/stage/sample_timetable.dart';
import 'package:numer_app/core/modules/module_camera.dart';
import 'package:numer_app/features/rooms/rooms.dart';
import 'package:numer_app/features/schedule/schedule.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _page = Size(402, 874);
const _width = 600.0;

// a monday morning of the timetable that ships with the app
final _classTime = DateTime.utc(2027, 1, 11, 5);

// takes the pictures of assets/campus from the real screens with the data of the
// tour, scripts/take_campus_looks.sh runs it
void main() {
  final out = Platform.environment['OUT']!;
  setUpAll(() async {
    final fonts = Platform.environment['FONTS']!;
    for (final (family, files) in [
      (
        'Roboto',
        ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf'],
      ),
      ('MaterialIcons', ['MaterialIcons-Regular.otf']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(
          File('$fonts/$file').readAsBytes().then(ByteData.sublistView),
        );
      }
      await loader.load();
    }
    // the font of the tests has no tenge
    final tenge = File(Platform.environment['TENGE_FONT']!).readAsBytes();
    await (FontLoader(
      'Tenge',
    )..addFont(tenge.then(ByteData.sublistView))).load();
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final brightness in Brightness.values) {
      testWidgets('$locale $brightness', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = _page;
        addTearDown(tester.view.reset);
        final words = await AppLocalizations.delegate.load(locale);
        await tester.runAsync(
          () => Future.wait([
            rootBundle.loadString('assets/schedule/classes.json'),
            rootBundle.loadString('assets/schedule/requirements.json'),
            rootBundle.loadString('assets/rooms/schedule.json'),
          ]),
        );
        SharedPreferences.setMockInitialValues({'rooms_block_v1': '7'});
        final now = DateTime.now();
        final clock = (await tester.runAsync(() => TourTimetable.clock(now)))!;
        final pages = {
          'events': sampleEvents(words, now),
          'muto': sampleMarket(words, now),
          'clavis': samplePiano(words.tourStudent, now),
          'rooms': RoomsScreen(
            source: _Rooms(_classTime),
            now: () => _classTime,
            open: (_) async => false,
          ),
          'schedule': ScheduleScreen(
            source: TourTimetable(clock),
            openPlans: TourClassPlans.new,
            now: () => clock,
          ),
        };
        final base = NumerTheme.build(
          seed: const Color(0xFF448AFF),
          brightness: brightness,
        );
        final theme = base.copyWith(
          platform: TargetPlatform.android,
          textTheme: base.textTheme.apply(fontFamilyFallback: ['Tenge']),
        );
        for (final MapEntry(key: id, value: page) in pages.entries) {
          final boundary = GlobalKey();
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey(id),
              debugShowCheckedModeBanner: false,
              theme: theme,
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: RepaintBoundary(key: boundary, child: page),
            ),
          );
          for (var frame = 0; frame < 40; frame++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 5)),
            );
            await tester.pump(const Duration(milliseconds: 50));
          }
          // a plain tone stands in for every photo
          for (final photo
              in tester.allRenderObjects.whereType<RenderImage>()) {
            photo
              ..color = theme.colorScheme.surfaceContainerHighest
              ..colorBlendMode = BlendMode.src;
          }
          await tester.pump();
          final header = find.byType(SliverAppBar).evaluate().first;
          final top = (header.findRenderObject()! as RenderSliver)
              .geometry!
              .paintExtent;
          await tester.runAsync(() async {
            final scale = _width / _page.width;
            final whole =
                await (boundary.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary)
                    .toImage(pixelRatio: scale);
            final recorder = ui.PictureRecorder();
            Canvas(recorder).drawImage(whole, Offset(0, -top * scale), Paint());
            final image = await recorder.endRecording().toImage(
              _width.round(),
              (_width * moduleShotAspect).round(),
            );
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File(
              '$out/${id}_${brightness.name}_${locale.languageCode}.png',
            ).writeAsBytesSync(png!.buffer.asUint8List());
          });
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}

class _Rooms implements RoomScheduleSource {
  const _Rooms(this.now);
  final DateTime now;

  @override
  Future<RoomSchedule> saved() async => RoomSchedule.parse(
    await rootBundle.loadString('assets/rooms/schedule.json'),
    checkedAt: now,
  );

  @override
  Future<RoomSchedule?> latest() async => null;
}
