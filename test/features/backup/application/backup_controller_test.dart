import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/backup/application/backup_controller.dart';
import 'package:habloom/features/backup/application/backup_providers.dart';
import 'package:habloom/features/backup/data/drift_backup_store.dart';
import 'package:habloom/features/backup/domain/background_runner.dart';
import 'package:habloom/features/backup/domain/backup_codec.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_merge.dart';
import 'package:habloom/features/backup/domain/backup_parse_result.dart';
import 'package:habloom/features/backup/domain/backup_store.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';

import '../../../helpers/backup_fixtures.dart';
import '../../../helpers/fake_backup_files.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

/// A [BackupStore] whose merge always fails, as a rolled-back transaction.
final class _FailingMergeStore implements BackupStore {
  const new(this._inner);

  final BackupStore _inner;

  @override
  Future<BackupSnapshot> snapshot() => _inner.snapshot();

  @override
  Future<Set<String>> habitIds() => _inner.habitIds();

  @override
  Future<BackupMergePlan> merge(BackupDocument document, DateTime now) async =>
      throw Exception('rolled back');
}

/// A [BackupStore] that records the `now` it was given.
final class _RecordingStore implements BackupStore {
  new(this._inner);

  final BackupStore _inner;
  DateTime? mergedAt;

  @override
  Future<BackupSnapshot> snapshot() => _inner.snapshot();

  @override
  Future<Set<String>> habitIds() => _inner.habitIds();

  @override
  Future<BackupMergePlan> merge(BackupDocument document, DateTime now) {
    mergedAt = now;
    return _inner.merge(document, now);
  }
}

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late FakeBackupFiles files;
  late ProviderContainer container;

  // Tuesday 2026-11-03 09:00 local.
  final testNow = DateTime(2026, 11, 3, 9);

  ProviderContainer createContainer(
    AppDatabase database, {
    BackupStore? store,
    BackgroundRunner run = runInline,
  }) => ProviderContainer.test(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      clockProvider.overrideWithValue(clock),
      ...fakeBackupOverrides(files: files, run: run),
      if (store != null) backupStoreProvider.overrideWithValue(store),
    ],
  );

  setUp(() {
    db = createTestDatabase();
    clock = FakeClock(testNow);
    files = FakeBackupFiles();
    container = createContainer(db);
  });
  tearDown(() => db.close());

  BackupController controller() {
    container.listen(backupControllerProvider, (_, _) {});
    return container.read(backupControllerProvider.notifier);
  }

  BackupBusy busy() => container.read(backupControllerProvider);

  Future<DateTime?> lastExport(ProviderContainer c) {
    c.listen(lastExportProvider, (_, _) {});
    return c.read(lastExportProvider.future);
  }

  Future<BackupSnapshot> rows() => DriftBackupStore(db).snapshot();

  Future<void> seedSample() =>
      DriftBackupStore(db).merge(sampleBackupDocument(), testNow.toUtc());

  group('export', () {
    test('saves the full snapshot under the dated file name', () async {
      await seedSample();

      final outcome = await controller().export();

      expect(outcome, ExportOutcome.saved);
      expect(files.savedName, 'habloom-backup-2026-11-03.json');
      final parsed = BackupCodec.parse(files.savedText!) as BackupParsed;
      final snapshot = await rows();
      expect(parsed.document.exportedAt, testNow.toUtc());
      expect(parsed.document.habits, unorderedEquals(snapshot.habits));
      expect(parsed.document.checkIns, unorderedEquals(snapshot.checkIns));
      expect(await lastExport(container), testNow.toUtc());
      expect(busy(), BackupBusy.idle);
    });

    test('works with zero habits', () async {
      expect(await controller().export(), ExportOutcome.saved);

      final parsed = BackupCodec.parse(files.savedText!) as BackupParsed;
      expect(parsed.document.habits, isEmpty);
      expect(parsed.document.checkIns, isEmpty);
    });

    test('a cancel leaves the last export unchanged', () async {
      files.cancelSave = true;

      expect(await controller().export(), ExportOutcome.cancelled);
      expect(await lastExport(container), isNull);
      expect(busy(), BackupBusy.idle);
    });

    test('a failure leaves the last export unchanged', () async {
      files.saveError = const FileSystemFailure();

      expect(await controller().export(), ExportOutcome.failed);
      expect(await lastExport(container), isNull);
      expect(busy(), BackupBusy.idle);
    });

    test('is busy while saving; a second call does nothing', () async {
      final gate = Completer<void>();
      files.gate = gate;
      final first = controller().export();
      await pumpEventQueue();

      expect(busy(), BackupBusy.exporting);
      expect(await controller().export(), ExportOutcome.cancelled);
      expect(await controller().prepareImport(), const ImportCancelled());
      expect(files.saveCalls, 1);
      expect(files.pickCalls, 0);

      gate.complete();
      expect(await first, ExportOutcome.saved);
      expect(busy(), BackupBusy.idle);
    });

    test('the last export date survives a restart (AC2)', () async {
      final dir = await Directory.systemTemp.createTemp('habloom_backup');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/habloom.sqlite');

      final firstDb = createFileTestDatabase(file);
      final first = createContainer(firstDb)
        ..listen(backupControllerProvider, (_, _) {});
      expect(
        await first.read(backupControllerProvider.notifier).export(),
        ExportOutcome.saved,
      );
      first.dispose();
      await firstDb.close();

      final secondDb = createFileTestDatabase(file);
      addTearDown(secondDb.close);
      final second = createContainer(secondDb);
      addTearDown(second.dispose);

      final restored = await lastExport(second);
      expect(restored, testNow.toUtc());
      expect(
        LocalDate.fromDateTime(restored!.toLocal()),
        LocalDate(2026, 11, 3),
      );
    });
  });

  group('prepareImport', () {
    Future<void> expectUnchanged(Future<void> Function() action) async {
      await seedSample();
      final before = await rows();
      await action();
      final after = await rows();
      expect(after.habits, unorderedEquals(before.habits));
      expect(after.checkIns, unorderedEquals(before.checkIns));
    }

    test('a cancelled pick → cancelled, idle', () async {
      await expectUnchanged(() async {
        expect(await controller().prepareImport(), const ImportCancelled());
      });
      expect(busy(), BackupBusy.idle);
    });

    test('a gateway exception → unreadable, idle', () async {
      files.pickError = const FileSystemFailure();

      await expectUnchanged(() async {
        expect(await controller().prepareImport(), const ImportUnreadable());
      });
      expect(busy(), BackupBusy.idle);
    });

    final rejected = <String, (List<int>, BackupParseError)>{
      // Not UTF-8 text cannot be JSON: an image, a zip.
      'non-UTF-8 bytes': (
        [0xFF, 0xD8, 0xFF, 0xE0],
        BackupParseError.notABackup,
      ),
      'not JSON': (utf8.encode('hello'), BackupParseError.notABackup),
      'another format': (
        utf8.encode('{"format": "other"}'),
        BackupParseError.notABackup,
      ),
      'a newer version': (
        utf8.encode('{"format": "habloom-backup", "version": 2, "habits": []}'),
        BackupParseError.newerVersion,
      ),
      'a corrupt record': (
        utf8.encode(
          BackupCodec.encode(sampleBackupDocument()).replaceFirst(
            '"startDate": "2026-10-01"',
            '"startDate": "2026-02-30"',
          ),
        ),
        BackupParseError.corrupt,
      ),
    };
    for (final MapEntry(key: name, value: (bytes, error)) in rejected.entries) {
      test('$name → rejected(${error.name}), idle, nothing written', () async {
        files.pickBytes = bytes;

        await expectUnchanged(() async {
          expect(await controller().prepareImport(), ImportRejected(error));
        });
        expect(busy(), BackupBusy.idle);
      });
    }

    test('a check-in whose habit is nowhere → rejected(corrupt)', () async {
      final sample = sampleBackupDocument();
      files.pickText(
        BackupCodec.encode(
          sample.copyWith(
            checkIns: [
              ...sample.checkIns,
              backupCheckIn(
                id: 'dangling',
                habitId: 'nowhere',
                date: LocalDate(2026, 10, 1),
              ),
            ],
          ),
        ),
      );

      await expectUnchanged(() async {
        expect(
          await controller().prepareImport(),
          const ImportRejected(BackupParseError.corrupt),
        );
      });
    });

    test('a check-in whose habit exists only locally is accepted', () async {
      await seedSample();
      files.pickText(
        BackupCodec.encode(
          BackupDocument(
            exportedAt: sampleExportedAt,
            habits: const [],
            checkIns: [
              backupCheckIn(
                id: 'new',
                habitId: 'habit-5',
                date: LocalDate(2026, 10, 31),
              ),
            ],
          ),
        ),
      );

      expect(await controller().prepareImport(), isA<ImportReady>());
    });

    test(
      'a valid file → ready with its counts, still busy, nothing written',
      () async {
        files.pickText(BackupCodec.encode(sampleBackupDocument()));

        final result = await controller().prepareImport();

        expect(result, isA<ImportReady>());
        final ready = result as ImportReady;
        expect(ready.document, sampleBackupDocument());
        expect(ready.exportedAt, sampleExportedAt);
        expect(ready.habitCount, 4);
        expect(ready.checkInCount, 120);
        expect(busy(), BackupBusy.importing);
        expect((await rows()).habits, isEmpty);
      },
    );

    test('cancelImport returns to idle and writes nothing', () async {
      files.pickText(BackupCodec.encode(sampleBackupDocument()));
      await controller().prepareImport();

      controller().cancelImport();

      expect(busy(), BackupBusy.idle);
      expect((await rows()).habits, isEmpty);
    });
  });

  group('confirmImport', () {
    test('into an empty database inserts every row', () async {
      final outcome = await controller().confirmImport(sampleBackupDocument());

      expect(
        outcome,
        const ImportMerged(habitsChanged: 5, checkInsChanged: 122),
      );
      expect((await rows()).checkIns, hasLength(122));
      expect(busy(), BackupBusy.idle);
    });

    test('after prepareImport, through the busy state', () async {
      files.pickText(BackupCodec.encode(sampleBackupDocument()));
      final ready = await controller().prepareImport() as ImportReady;

      final outcome = await controller().confirmImport(ready.document);

      expect(outcome, isA<ImportMerged>());
      expect(busy(), BackupBusy.idle);
    });

    test('importing the same file twice changes nothing (AC12)', () async {
      await controller().confirmImport(sampleBackupDocument());
      final before = await rows();

      final outcome = await controller().confirmImport(sampleBackupDocument());

      expect(outcome, const ImportMerged(habitsChanged: 0, checkInsChanged: 0));
      expect((outcome as ImportMerged).isUpToDate, isTrue);
      final after = await rows();
      expect(after.habits, unorderedEquals(before.habits));
      expect(after.checkIns, unorderedEquals(before.checkIns));
    });

    test('importing a same-phone export changes nothing', () async {
      await seedSample();
      await controller().export();
      final exported = BackupCodec.parse(files.savedText!) as BackupParsed;

      expect(
        await controller().confirmImport(exported.document),
        const ImportMerged(habitsChanged: 0, checkInsChanged: 0),
      );
    });

    test('a failing merge → failed, idle (AC13)', () async {
      container = createContainer(
        db,
        store: _FailingMergeStore(DriftBackupStore(db)),
      );

      expect(
        await controller().confirmImport(sampleBackupDocument()),
        const ImportFailed(),
      );
      expect(busy(), BackupBusy.idle);
      expect((await rows()).habits, isEmpty);
    });

    test('the merge stamp comes from the clock', () async {
      final store = _RecordingStore(DriftBackupStore(db));
      container = createContainer(db, store: store);
      clock.set(DateTime(2026, 11, 4, 18, 30));

      await controller().confirmImport(sampleBackupDocument());

      expect(store.mergedAt, DateTime(2026, 11, 4, 18, 30).toUtc());
    });
  });

  group('onboarding state is device-local (spec 008 AC14)', () {
    for (final progress in const <OnboardingProgress>[
      OnboardingInProgress(
        OnboardingStep.firstHabit,
        permissionRequested: false,
      ),
      OnboardingDone(),
    ]) {
      test('$progress is not exported', () async {
        await seedOnboardingProgress(db, progress);
        await seedSample();

        expect(await controller().export(), ExportOutcome.saved);

        final text = files.savedText!;
        expect(text, isNot(contains('onboarding')));
        final json = jsonDecode(text) as Map<String, Object?>;
        expect(json['settings'], <String, Object?>{});
      });

      test('importing leaves $progress unchanged', () async {
        await seedOnboardingProgress(db, progress);

        await controller().confirmImport(sampleBackupDocument());

        expect(await readOnboardingProgress(db), progress);
      });
    }
  });

  test('export, prepare and confirm also work on real isolates', () async {
    container = createContainer(db, run: Isolate.run);
    await seedSample();

    expect(await controller().export(), ExportOutcome.saved);
    files.pickBytes = files.savedBytes;
    final ready = await controller().prepareImport() as ImportReady;
    expect(ready.habitCount, 4);
    expect(ready.checkInCount, 120);
    expect(
      await controller().confirmImport(ready.document),
      const ImportMerged(habitsChanged: 0, checkInsChanged: 0),
    );

    files.pickBytes = [0xFF, 0xD8];
    expect(
      await controller().prepareImport(),
      const ImportRejected(BackupParseError.notABackup),
    );
  });
}
