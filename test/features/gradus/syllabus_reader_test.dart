import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/features/gradus/gradus.dart';

class _Importer implements gradus.SyllabusImporter {
  Future<gradus.SyllabusDraft?> Function() answer = () async => null;

  @override
  Future<gradus.SyllabusDraft?> importFromFile() => answer();
}

const _found = gradus.SyllabusDraft(
  title: 'Physics',
  assessments: [
    gradus.SyllabusAssessment(name: 'Midterm', weight: 60),
    gradus.SyllabusAssessment(name: 'Final', weight: 50),
  ],
);

void main() {
  final importer = _Importer();
  final made = <Uri>[];
  var tokens = 0;
  Uri? address;
  String? account;
  late SyllabusReader reader;

  setUp(() {
    made.clear();
    tokens = 0;
    address = Uri.parse('https://gpa.example');
    account = 'u1';
    importer.answer = () async => _found;
    reader = SyllabusReader(
      address: () => address,
      session: ModuleSession(
        idToken: ({bool forceRefresh = false}) async {
          tokens++;
          return 'token';
        },
        currentUid: () => account,
        signOut: () async {},
      ),
      create:
          ({required baseUri, required idToken, required onSessionExpired}) {
            made.add(baseUri);
            return importer;
          },
    );
  });

  Matcher fails(SyllabusImportProblem problem) => throwsA(
    isA<SyllabusImportFailure>().having((f) => f.problem, 'problem', problem),
  );

  test('nothing is made before a file is asked for', () async {
    expect(reader.isAvailable, isTrue);
    expect(made, isEmpty);
    expect(tokens, 0);

    await reader.read('u1');
    await reader.read('u1');
    expect(made, hasLength(1));
  });

  test('weights above the full one arrive as they were read', () async {
    final work = await reader.read('u1');
    expect(work!.map((item) => (item.name, item.weight)), [
      ('Midterm', 60),
      ('Final', 50),
    ]);
    expect({for (final item in work) item.id}, hasLength(2));
  });

  test('a cancelled picker is no problem', () async {
    importer.answer = () async => null;
    expect(await reader.read('u1'), isNull);
  });

  test('an answer for another account is dropped', () async {
    importer.answer = () async {
      account = 'u2';
      return _found;
    };
    expect(await reader.read('u1'), isNull);
  });

  test('without assignments nothing was found', () {
    importer.answer = () async => const gradus.SyllabusDraft(title: 'Physics');
    expect(reader.read('u1'), fails(SyllabusImportProblem.nothingFound));
  });

  test('a broken connection or picker is named', () async {
    importer.answer = () async => throw const HandshakeException();
    await expectLater(reader.read('u1'), fails(SyllabusImportProblem.network));
    importer.answer = () async => throw PlatformException(code: 'busy');
    await expectLater(
      reader.read('u1'),
      fails(SyllabusImportProblem.unavailable),
    );
  });

  test('without its server it is not offered', () async {
    address = null;
    expect(reader.isAvailable, isFalse);
    await expectLater(
      reader.read('u1'),
      fails(SyllabusImportProblem.unavailable),
    );
    expect(made, isEmpty);
  });
}
