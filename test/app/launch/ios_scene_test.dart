import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // an app built with the ios 27 sdk crashes at launch without a scene
  test('the ios app names its scene and the delegate exists', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final scene = plist.split('<key>UIApplicationSceneManifest</key>').last;

    expect(plist, contains('<key>UIApplicationSceneManifest</key>'));
    expect(scene, contains(r'$(PRODUCT_MODULE_NAME).SceneDelegate'));
    expect(
      File('ios/Runner/SceneDelegate.swift').readAsStringSync(),
      contains('class SceneDelegate: FlutterSceneDelegate'),
    );
    expect(
      File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
      contains('SceneDelegate.swift in Sources'),
    );
  });
}
