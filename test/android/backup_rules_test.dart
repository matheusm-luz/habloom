import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/connection.dart';

/// Checks that Android Auto Backup and device transfer carry the database
/// (spec 007, AC14), and that the rules match the connection's journal mode:
/// in WAL mode recent writes sit in `habloom.sqlite-wal`, which would then
/// have to be backed up too.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const database = 'app_flutter/habloom.sqlite';
  const dir = 'android/app/src/main/res/xml';
  final backupRules = File('$dir/backup_rules.xml').readAsStringSync();
  final extractionRules = File('$dir/data_extraction_rules.xml')
      .readAsStringSync();

  /// The body of the first `<tag>` element of [xml].
  String section(String xml, String tag) =>
      RegExp('<$tag>([\\s\\S]*?)</$tag>').firstMatch(xml)?.group(1) ?? '';

  bool includes(String xml, String path) =>
      xml.contains('<include domain="root" path="$path" />');

  final sections = {
    'backup_rules.xml (API 23-30)': section(backupRules, 'full-backup-content'),
    'data_extraction_rules.xml cloud-backup': section(
      extractionRules,
      'cloud-backup',
    ),
    'data_extraction_rules.xml device-transfer': section(
      extractionRules,
      'device-transfer',
    ),
  };

  for (final MapEntry(key: name, value: body) in sections.entries) {
    test('$name includes the database file', () {
      expect(includes(body, database), isTrue);
    });
  }

  test("the app's connection is not in WAL mode unless the rules carry the "
      'WAL files', () async {
    final tempDir = await Directory.systemTemp.createTemp('habloom_journal');
    addTearDown(() async {
      try {
        await tempDir.delete(recursive: true);
      } on FileSystemException {
        // Windows: the shared drift isolate may still hold the file open.
      }
    });
    final db = AppDatabase(
      openAppDatabaseConnection(
        databasePath: () async => '${tempDir.path}/habloom.sqlite',
        tempDirectoryPath: () async => tempDir.path,
      ),
    );

    final row = await db.customSelect('PRAGMA journal_mode').getSingle();
    final mode = row.read<String>('journal_mode').toLowerCase();
    await db.close();

    final rulesCarryWal = sections.values.every(
      (body) =>
          includes(body, '$database-wal') && includes(body, '$database-shm'),
    );
    if (!rulesCarryWal) {
      expect(mode, isNot('wal'));
    }
    expect(mode, 'delete');
  });
}
