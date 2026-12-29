import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/campus/campus_look.dart';
import 'package:numer_app/l10n/app_localizations.dart';

void main() {
  test('a module without a drawing has its picture in each look', () {
    for (final module in moduleRegistry) {
      if (module.section != ModuleSection.campus) continue;
      if (module.preview != null) continue;
      for (final locale in AppLocalizations.supportedLocales) {
        for (final look in Brightness.values) {
          final name = '${module.id}_${look.name}_${locale.languageCode}.webp';
          expect(
            File('assets/campus/$name').existsSync(),
            isTrue,
            reason: name,
          );
        }
      }
    }
  });

  test('the pictures follow the accent', () {
    expect(
      campusLookTint(Colors.green),
      isNot(campusLookTint(Colors.deepPurple)),
    );
    expect(campusLookTint(Colors.black), campusLookTint(Colors.grey));
  });
}
