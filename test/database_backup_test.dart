import 'dart:ffi' show DynamicLibrary;
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindful/core/database/app_database.dart';
import 'package:mindful/core/utils/database_backup.dart';
import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory dir;
  late File live, backup;
  late int closed;
  late int version;
  setUpAll(() {
    if (Platform.isLinux) {
      open.overrideFor(
          OperatingSystem.linux, () => DynamicLibrary.open('libsqlite3.so.0'));
    }
  });
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('mindful-transfer-');
    closed = 0;
    live =
        await File('${dir.path}/Mindful.sqlite').writeAsString('existing data');
    backup = File('${dir.path}/backup.sqlite');
    final db = AppDatabase(NativeDatabase(File('${dir.path}/original.sqlite')));
    try {
      version = db.schemaVersion;
      final dao = db.uniqueRecordsDao;
      final settings = await dao.loadMindfulSettings();
      await dao.saveMindfulSettings(
          settings.copyWith(username: 'پارسا', localeCode: 'fa'));
      await backup.writeAsBytes(await snapshotDatabase(db, dir));
    } finally {
      await db.close();
    }
  });
  tearDown(() async {
    final leftovers = dir.listSync().whereType<Directory>().length;
    await dir.delete(recursive: true);
    expect(leftovers, 0);
  });
  Future<void> restore() => restoreDatabase(
        source: backup,
        destination: live,
        maxVersion: version,
        closeDatabase: () async {
          closed++;
        },
      );
  test('export and restore a real Drift database, preserving Persian settings',
      () async {
    await restore();
    expect(closed, 1);
    expect(await live.readAsBytes(), await backup.readAsBytes());
    final db = AppDatabase(NativeDatabase(live));
    try {
      final settings = await db.uniqueRecordsDao.loadMindfulSettings();
      expect(settings.username, 'پارسا');
      expect(settings.localeCode, 'fa');
    } finally {
      await db.close();
    }
  });
  for (final issue in ['missing', 'truncated', 'unrelated', 'future version']) {
    test('reject $issue file before closing or replacing current data',
        () async {
      if (issue == 'missing') {
        await backup.delete();
      } else if (issue == 'truncated') {
        await backup
            .writeAsBytes((await backup.readAsBytes()).take(124).toList());
      } else {
        if (issue == 'unrelated') await backup.delete();
        final db = sqlite3.open(backup.path);
        try {
          db.userVersion = issue == 'unrelated' ? version : version + 1;
          if (issue == 'unrelated') {
            db.execute('CREATE TABLE other (id INTEGER)');
          }
        } finally {
          db.dispose();
        }
      }
      await expectLater(restore(), throwsA(isA<Exception>()));
      expect(closed, 0);
      expect(await live.readAsString(), 'existing data');
    });
  }
}
