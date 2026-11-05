import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'fake_backup_files.dart';

void main() {
  group('FakeBackupFiles.save', () {
    test('records the name and bytes and reports saved', () async {
      final files = FakeBackupFiles();

      expect(await files.save('a.json', [1, 2]), isTrue);
      expect(files.savedName, 'a.json');
      expect(files.savedBytes, [1, 2]);
      expect(files.saveCalls, 1);
    });

    test('reports a cancel and records nothing', () async {
      final files = FakeBackupFiles()..cancelSave = true;

      expect(await files.save('a.json', [1]), isFalse);
      expect(files.savedName, isNull);
      expect(files.saveCalls, 1);
    });

    test('throws the scripted error', () async {
      final files = FakeBackupFiles()..saveError = const FileSystemFailure();

      await expectLater(
        files.save('a.json', [1]),
        throwsA(isA<FileSystemFailure>()),
      );
      expect(files.savedName, isNull);
    });

    test('waits for the gate before answering', () async {
      final gate = Completer<void>();
      final files = FakeBackupFiles()..gate = gate;
      var done = false;
      unawaited(files.save('a.json', [1]).then((_) => done = true));
      await pumpEventQueue();

      expect(done, isFalse);
      gate.complete();
      await pumpEventQueue();
      expect(done, isTrue);
      expect(files.savedName, 'a.json');
    });
  });

  group('FakeBackupFiles.pick', () {
    test('returns the scripted bytes', () async {
      final files = FakeBackupFiles()..pickBytes = [7, 8];

      expect(await files.pick(), [7, 8]);
      expect(files.pickCalls, 1);
    });

    test('returns null when nothing is scripted (cancel)', () async {
      expect(await FakeBackupFiles().pick(), isNull);
    });

    test('pickText scripts UTF-8 bytes', () async {
      final files = FakeBackupFiles()..pickText('olá');

      expect(await files.pick(), [111, 108, 195, 161]);
    });

    test('throws the scripted error', () async {
      final files = FakeBackupFiles()..pickError = const FileSystemFailure();

      await expectLater(files.pick(), throwsA(isA<FileSystemFailure>()));
    });

    test('waits for the gate before answering', () async {
      final gate = Completer<void>();
      final files = FakeBackupFiles()
        ..gate = gate
        ..pickBytes = [1];
      List<int>? result;
      unawaited(files.pick().then((bytes) => result = bytes));
      await pumpEventQueue();

      expect(result, isNull);
      gate.complete();
      await pumpEventQueue();
      expect(result, [1]);
    });
  });
}
