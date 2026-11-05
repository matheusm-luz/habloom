// Prints timings for the plan's large-file decision (plan › Risks).
// ignore_for_file: avoid_print

import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/backup/domain/backup_codec.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_merge.dart';
import 'package:habloom/features/backup/domain/backup_parse_result.dart';

import '../../../helpers/backup_fixtures.dart';

/// Five years of data: 20 habits, each checked on every one of 1800 days.
BackupDocument fiveYears() {
  final start = LocalDate(2021, 11, 1);
  final habits = [
    for (var h = 0; h < 20; h++)
      backupHabit(id: 'habit-$h', sortOrder: h, startDate: start),
  ];
  final checkIns = [
    for (var h = 0; h < 20; h++)
      for (var d = 0; d < 1800; d++)
        backupCheckIn(
          id: 'check-$h-$d',
          habitId: 'habit-$h',
          date: start.plusDays(d),
        ),
  ];
  return BackupDocument(
    exportedAt: sampleExportedAt,
    habits: habits,
    checkIns: checkIns,
  );
}

/// The median of [runs] timings of [action], in milliseconds.
double medianMs(int runs, void Function() action) {
  final times = <int>[];
  for (var i = 0; i < runs; i++) {
    final watch = Stopwatch()..start();
    action();
    times.add(watch.elapsedMicroseconds);
  }
  times.sort();
  return times[runs ~/ 2] / 1000;
}

void main() {
  test('parse and plan a five-year backup', () {
    final document = fiveYears();
    final text = BackupCodec.encode(document);
    final now = DateTime.utc(2026, 11, 3, 12);
    const empty = BackupSnapshot(habits: [], checkIns: []);
    final full = BackupSnapshot(
      habits: document.habits,
      checkIns: document.checkIns,
    );

    final parsed = BackupCodec.parse(text) as BackupParsed;
    expect(parsed.document.habits, hasLength(20));
    expect(parsed.document.checkIns, hasLength(36000));

    final intoEmpty = planMerge(local: empty, incoming: document, now: now);
    expect(intoEmpty.habitsChanged, 20);
    expect(intoEmpty.checkInsChanged, 36000);
    final intoFull = planMerge(local: full, incoming: document, now: now);
    expect(intoFull.isEmpty, isTrue);

    final parseMs = medianMs(5, () => BackupCodec.parse(text));
    final planEmptyMs = medianMs(
      5,
      () => planMerge(local: empty, incoming: document, now: now),
    );
    final planFullMs = medianMs(
      5,
      () => planMerge(local: full, incoming: document, now: now),
    );
    print(
      'five-year backup: ${(text.length / 1024 / 1024).toStringAsFixed(1)} MB; '
      'parse ${parseMs.toStringAsFixed(1)} ms, '
      'plan into empty ${planEmptyMs.toStringAsFixed(1)} ms, '
      'plan into full ${planFullMs.toStringAsFixed(1)} ms (medians of 5)',
    );
  });

  test('parse on a real isolate returns the same document', () async {
    final document = fiveYears();
    final text = BackupCodec.encode(document);
    final watch = Stopwatch()..start();

    final parsed = await Isolate.run(() => BackupCodec.parse(text));

    print(
      'five-year parse through Isolate.run: '
      '${watch.elapsedMilliseconds} ms wall time',
    );
    expect(parsed, BackupParsed(document));
  });
}
