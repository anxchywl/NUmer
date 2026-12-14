import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'sessions_calendar.dart';

class ExportService {
  ExportService._();

  static Future<Directory> _getTargetDirectory() async {
    if (Platform.isAndroid) {
      // Use External Storage Directory for better user visibility
      // (usually Android/data/com.package/files)
      // This doesn't require extra permissions on modern Android.
      return await getExternalStorageDirectory() ??
          await getApplicationDocumentsDirectory();
    } else if (Platform.isIOS) {
      return await getApplicationDocumentsDirectory();
    } else {
      return await getDownloadsDirectory() ??
          await getApplicationDocumentsDirectory();
    }
  }

  static Future<void> _cleanupOldFiles() async {
    try {
      final directory = await _getTargetDirectory();
      if (await directory.exists()) {
        final files = directory.listSync();
        for (final file in files) {
          if (file is File) {
            final name = file.path.split(Platform.pathSeparator).last;
            // Matches:
            // numer_sessions_...
            // habits_... (based on habitReportFileName)
            if (name.startsWith('numer_sessions_') ||
                name.startsWith('habits_')) {
              await file.delete();
            }
          }
        }
      }
    } catch (e) {
      // Ignore cleanup errors to not block export
    }
  }

  static Future<String> exportSessionsToCalendar({
    required String? courseId,
    required String exportTitle,
    required DateTime sinceDate,
    required DateTime untilDate,
    required Map<String, String> courseNames,
    required AppLocalizations l10n,
  }) async {
    await _cleanupOldFiles();

    final allSessions = await Storage.getSessions();

    final sessions = allSessions.where((s) {
      if (courseId != null && s['courseId'] != courseId) return false;
      final start = s['startUtc'] as DateTime;
      return (start.isAtSameMomentAs(sinceDate) || start.isAfter(sinceDate)) &&
          start.isBefore(untilDate) &&
          (s['seconds'] as int) > 0;
    }).toList();

    if (sessions.isEmpty) throw Exception(l10n.sessionsFound(0));

    final directory = await _getTargetDirectory();

    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final safeName = exportTitle
        .replaceAll(RegExp(r'[^\w\s]+'), '')
        .replaceAll(' ', '_');
    final fileName = 'numer_sessions_${safeName}_$timestamp.ics';
    final path = '${directory.path}/$fileName';
    final file = File(path);
    await file.writeAsString(
      sessionsCalendar(
        l10n,
        sessions: sessions,
        courseNames: courseNames,
        writtenAt: DateTime.now(),
      ),
    );

    return path;
  }
}
