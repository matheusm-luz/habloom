import 'dart:async';
import 'dart:convert';

import 'package:habloom/features/backup/domain/backup_files.dart';

/// An error a [FakeBackupFiles] can be scripted to throw.
final class FileSystemFailure implements Exception {
  const new();
}

/// An in-memory [BackupFiles] for tests: records what was saved, returns
/// scripted pick results, and can cancel, throw or wait on [gate].
final class FakeBackupFiles implements BackupFiles {
  /// When set, [save] and [pick] wait for it before answering.
  Completer<void>? gate;

  /// When `true`, [save] reports a cancel.
  bool cancelSave = false;

  /// When set, [save] throws it.
  Exception? saveError;

  /// What [pick] returns; `null` stands for a cancel.
  List<int>? pickBytes;

  /// When set, [pick] throws it.
  Exception? pickError;

  String? savedName;
  List<int>? savedBytes;
  int saveCalls = 0;
  int pickCalls = 0;

  /// The text [savedBytes] holds, decoded as UTF-8.
  String? get savedText => switch (savedBytes) {
    final bytes? => utf8.decode(bytes),
    null => null,
  };

  /// Scripts [pick] to return [text] encoded as UTF-8.
  void pickText(String text) => pickBytes = utf8.encode(text);

  @override
  Future<bool> save(String fileName, List<int> bytes) async {
    saveCalls++;
    await gate?.future;
    if (saveError case final error?) throw error;
    if (cancelSave) return false;
    savedName = fileName;
    savedBytes = List.of(bytes);
    return true;
  }

  @override
  Future<List<int>?> pick() async {
    pickCalls++;
    await gate?.future;
    if (pickError case final error?) throw error;
    return pickBytes;
  }
}
