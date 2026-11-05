import 'dart:convert';

import 'package:habloom/core/settings/app_settings_providers.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/features/backup/application/backup_providers.dart';
import 'package:habloom/features/backup/domain/background_runner.dart';
import 'package:habloom/features/backup/domain/backup_codec.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_parse_result.dart';
import 'package:meta/meta.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'backup_controller.g.dart';

/// What the backup screen is doing. Anything but [idle] disables its
/// buttons.
enum BackupBusy { idle, exporting, importing }

/// How an export ended. A call made while busy also reports [cancelled]: it
/// did nothing and shows no message.
enum ExportOutcome { saved, cancelled, failed }

/// The result of picking and reading a backup file, before anything is
/// written.
@immutable
sealed class ImportPreparation {
  const new();
}

/// The user cancelled the picker, or a call was made while busy.
final class ImportCancelled extends ImportPreparation {
  const new();

  @override
  bool operator ==(Object other) => other is ImportCancelled;

  @override
  int get hashCode => (ImportCancelled).hashCode;
}

/// The picked file could not be read at all.
final class ImportUnreadable extends ImportPreparation {
  const new();

  @override
  bool operator ==(Object other) => other is ImportUnreadable;

  @override
  int get hashCode => (ImportUnreadable).hashCode;
}

/// The file was read but is not an importable backup.
final class ImportRejected extends ImportPreparation {
  const new(this.error);

  final BackupParseError error;

  @override
  bool operator ==(Object other) =>
      other is ImportRejected && other.error == error;

  @override
  int get hashCode => error.hashCode;

  @override
  String toString() => 'ImportRejected(${error.name})';
}

/// A valid backup, waiting for the user to confirm. The controller stays
/// [BackupBusy.importing] until [BackupController.confirmImport] or
/// [BackupController.cancelImport].
final class ImportReady extends ImportPreparation {
  const new(this.document);

  final BackupDocument document;

  DateTime get exportedAt => document.exportedAt;

  /// Non-deleted habits in the file (archived ones count).
  int get habitCount => document.liveHabitCount;

  /// Non-deleted check-ins in the file.
  int get checkInCount => document.liveCheckInCount;
}

/// How a confirmed import ended.
@immutable
sealed class ImportOutcome {
  const new();
}

/// The merge committed. Both counts zero means nothing was newer.
final class ImportMerged extends ImportOutcome {
  const new({required this.habitsChanged, required this.checkInsChanged});

  final int habitsChanged;
  final int checkInsChanged;

  bool get isUpToDate => habitsChanged == 0 && checkInsChanged == 0;

  @override
  bool operator ==(Object other) =>
      other is ImportMerged &&
      other.habitsChanged == habitsChanged &&
      other.checkInsChanged == checkInsChanged;

  @override
  int get hashCode => Object.hash(habitsChanged, checkInsChanged);

  @override
  String toString() => 'ImportMerged($habitsChanged, $checkInsChanged)';
}

/// The merge failed and was rolled back; nothing was written.
final class ImportFailed extends ImportOutcome {
  const new();

  @override
  bool operator ==(Object other) => other is ImportFailed;

  @override
  int get hashCode => (ImportFailed).hashCode;
}

/// Runs export and import, one operation at a time (spec 007).
///
/// Kept alive so an operation that outlives the screen still resets the
/// state to [BackupBusy.idle] when it ends.
@Riverpod(keepAlive: true)
class BackupController extends _$BackupController {
  @override
  BackupBusy build() => BackupBusy.idle;

  /// Writes every habit and check-in to a file the user picks, then stores
  /// the export instant. Does nothing unless idle.
  Future<ExportOutcome> export() async {
    if (state != BackupBusy.idle) return ExportOutcome.cancelled;
    state = BackupBusy.exporting;
    try {
      final clock = ref.read(clockProvider);
      final snapshot = await ref.read(backupStoreProvider).snapshot();
      final document = BackupDocument(
        exportedAt: clock.now().toUtc(),
        habits: snapshot.habits,
        checkIns: snapshot.checkIns,
      );
      final bytes = await ref.read(backupRunnerProvider)(_encodeTask(document));
      final saved = await ref
          .read(backupFilesProvider)
          .save(BackupDocument.fileNameFor(clock.today()), bytes);
      if (!saved) return ExportOutcome.cancelled;
      await ref
          .read(appSettingsStoreProvider)
          .write(lastExportSettingKey, encodeLastExport(document.exportedAt));
      return ExportOutcome.saved;
    } on Exception {
      return ExportOutcome.failed;
    } finally {
      state = BackupBusy.idle;
    }
  }

  /// Lets the user pick a file and validates it without writing anything.
  /// On [ImportReady] the controller stays busy until [confirmImport] or
  /// [cancelImport]; otherwise it is idle again. Does nothing unless idle.
  Future<ImportPreparation> prepareImport() async {
    if (state != BackupBusy.idle) return const ImportCancelled();
    state = BackupBusy.importing;
    var ready = false;
    try {
      final result = await _readPicked();
      ready = result is ImportReady;
      return result;
    } on Exception {
      return const ImportUnreadable();
    } finally {
      if (!ready) state = BackupBusy.idle;
    }
  }

  Future<ImportPreparation> _readPicked() async {
    final bytes = await ref.read(backupFilesProvider).pick();
    if (bytes == null) return const ImportCancelled();
    switch (await ref.read(backupRunnerProvider)(_parseTask(bytes))) {
      case BackupRejected(:final error):
        return ImportRejected(error);
      case BackupParsed(:final document):
        final localIds = await ref.read(backupStoreProvider).habitIds();
        if (danglingCheckIns(document, localIds).isNotEmpty) {
          return const ImportRejected(BackupParseError.corrupt);
        }
        return ImportReady(document);
    }
  }

  /// [document] as UTF-8 JSON bytes; built here so the task captures only
  /// the document (see [BackgroundRunner]).
  static List<int> Function() _encodeTask(BackupDocument document) =>
      () => utf8.encode(BackupCodec.encode(document));

  /// [bytes] decoded and parsed. Bytes that are not UTF-8 text cannot be
  /// JSON (an image, an archive), so they are not a backup.
  static BackupParseResult Function() _parseTask(List<int> bytes) => () {
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      return const BackupRejected(BackupParseError.notABackup);
    }
    return BackupCodec.parse(text);
  };

  /// Ends an import the user did not confirm.
  void cancelImport() {
    if (state == BackupBusy.importing) state = BackupBusy.idle;
  }

  /// Merges [document] into the database in one transaction. Does nothing
  /// while an export runs.
  Future<ImportOutcome> confirmImport(BackupDocument document) async {
    if (state == BackupBusy.exporting) return const ImportFailed();
    state = BackupBusy.importing;
    try {
      final now = ref.read(clockProvider).now().toUtc();
      final plan = await ref.read(backupStoreProvider).merge(document, now);
      return ImportMerged(
        habitsChanged: plan.habitsChanged,
        checkInsChanged: plan.checkInsChanged,
      );
    } on Exception {
      return const ImportFailed();
    } finally {
      state = BackupBusy.idle;
    }
  }
}
