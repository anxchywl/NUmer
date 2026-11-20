import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride, TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/firebase_options.dart';

void main() {
  test('reads production', () {
    expect(firebaseEnvFrom('production'), FirebaseEnv.production);
  });

  test('reads staging', () {
    expect(firebaseEnvFrom('staging'), FirebaseEnv.staging);
  });

  test('accepts a staging project id', () {
    expect(stagingProjectIdFrom('some-staging'), 'some-staging');
  });

  test('refuses the production project as staging', () {
    expect(() => stagingProjectIdFrom('numer-60744'), throwsStateError);
  });

  group('production api key', () {
    FirebaseOptions optionsWith(String apiKey) => FirebaseOptions(
      apiKey: apiKey,
      appId: 'app',
      messagingSenderId: 'sender',
      projectId: 'project',
    );

    test('is required in a release build', () {
      expect(
        () => productionOptionsFrom('KEY', optionsWith(''), release: true),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('KEY'),
          ),
        ),
      );
    });

    test('is accepted in a release build when set', () {
      final options = optionsWith('key');
      expect(
        productionOptionsFrom('KEY', options, release: true),
        same(options),
      );
    });

    test('may be empty outside a release build', () {
      final options = optionsWith('');
      expect(
        productionOptionsFrom('KEY', options, release: false),
        same(options),
      );
    });
  });

  group('production platform options', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    const keys = {
      TargetPlatform.android: 'FIREBASE_ANDROID_API_KEY',
      TargetPlatform.iOS: 'FIREBASE_IOS_API_KEY',
      TargetPlatform.macOS: 'FIREBASE_IOS_API_KEY',
    };

    for (final MapEntry(key: platform, value: keyName) in keys.entries) {
      test('check the key of ${platform.name} in a release build', () {
        debugDefaultTargetPlatformOverride = platform;
        expect(
          () => DefaultFirebaseOptions.platformOptions(release: true),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              startsWith(keyName),
            ),
          ),
        );
        expect(
          DefaultFirebaseOptions.platformOptions(release: false).projectId,
          'numer-60744',
        );
      });
    }
  });

  test('refuses any other value', () {
    for (final value in ['', 'prod', 'Staging', 'emulator']) {
      expect(() => firebaseEnvFrom(value), throwsStateError, reason: value);
    }
  });
}
