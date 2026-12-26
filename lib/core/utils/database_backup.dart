import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:mindful/core/database/app_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// Export a consistent snapshot, including committed changes not yet checkpointed.
Future<Uint8List> snapshotDatabase(AppDatabase db, Directory parent) async {
  final work = await parent.createTemp('mindful-export-');
  try {
    final snapshot = File(p.join(work.path, 'export.sqlite'));
    await db.customStatement('VACUUM INTO ?', [snapshot.path]);
    return await snapshot.readAsBytes();
  } finally {
    await work.delete(recursive: true);
  }
}

// Use a separate function so the isolate never captures a live Drift connection.
Future<void> _validate(String path, int maxVersion) => Isolate.run(() {
      final db = sqlite3.open(path, mode: OpenMode.readOnly);
      try {
        db.execute('PRAGMA trusted_schema = OFF');
        if (db.userVersion < 1 ||
            db.userVersion > maxVersion ||
            db.select('PRAGMA quick_check(1)').single.values.single != 'ok') {
          throw const FormatException('Damaged or unsupported backup');
        }
        // These tables and columns are common to all supported Mindful schemas.
        db.select(
            'SELECT id, locale_code, is_onboarding_done FROM mindful_settings_table LIMIT 0');
        db.select(
            'SELECT id, start_date_time, duration_secs FROM focus_sessions_table LIMIT 0');
        db.select(
            'SELECT app_package, timer_sec FROM app_restriction_table LIMIT 0');
      } finally {
        db.dispose();
      }
    });

/// Stage beside the live database. An unreadable or invalid selection never
/// closes the app's database. Android replaces it in one same-filesystem rename.
Future<void> restoreDatabase({
  required File source,
  required File destination,
  required int maxVersion,
  required Future<void> Function() closeDatabase,
}) async {
  final work = await destination.parent.createTemp('mindful-import-');
  try {
    final staged = await source.copy(p.join(work.path, 'restore.sqlite'));
    await _validate(staged.path, maxVersion);
    await closeDatabase();
    await staged.rename(destination.path);
  } finally {
    await work.delete(recursive: true);
  }
}
