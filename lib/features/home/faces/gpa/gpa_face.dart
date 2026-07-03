import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../grid/home_widget.dart';
import 'gpa_face_data.dart';
import 'gpa_face_view.dart';

class GpaFace extends StatelessWidget {
  const GpaFace({super.key, required this.size, required this.onOpen});

  final HomeWidgetSize size;

  // null while the gpa module is not visible
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthController, String>(
      (auth) => auth.currentUser?.uid ?? '',
    );
    return GpaFaceView(
      size: size,
      data: GpaFaceData.of(context.watch<GradesStore>().overview(uid)),
      onOpen: onOpen,
    );
  }
}

class GpaFaceExample extends StatelessWidget {
  const GpaFaceExample({super.key, required this.size});

  final HomeWidgetSize size;

  @override
  Widget build(BuildContext context) => GpaFaceView(
    size: size,
    data: gpaExample(AppLocalizations.of(context)!),
    scrollable: false,
  );
}

GpaFaceData gpaExample(AppLocalizations l10n) {
  const grades = [
    ('A-', 6.0),
    ('B+', 6.0),
    ('A', 6.0),
    ('B', 4.0),
    ('B', 6.0),
    ('B+', 4.0),
  ];
  final names = l10n.homeExampleGrades.split(',');
  return GpaFaceData(
    semester: l10n.homeExampleSemester,
    gpa: 3.42,
    cgpa: 3.31,
    target: 3.5,
    credits: 32,
    courses: [
      for (final (i, (letter, credits)) in grades.indexed)
        GpaFaceCourse(
          name: names[i],
          letter: letter,
          credits: credits,
          isBest: letter == 'A',
        ),
    ],
  );
}
