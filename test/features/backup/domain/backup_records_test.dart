import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_records.dart';

import '../../../helpers/backup_fixtures.dart';

void main() {
  final created = DateTime.utc(2026, 10, 1, 11);
  final updated = DateTime.utc(2026, 10, 2, 11);
  final deleted = DateTime.utc(2026, 10, 3, 11);

  group('BackupHabit', () {
    BackupHabit habit({DateTime? deletedAt}) => BackupHabit(
      id: 'h1',
      createdAt: created,
      updatedAt: updated,
      deletedAt: deletedAt,
      name: 'Ler',
      iconKey: 'not-a-known-icon',
      scheduleType: 'weekdays',
      weekdaysMask: 21,
      startDate: LocalDate(2026, 10, 1),
      sortOrder: 2,
      archivedAt: updated,
      reminderTime: const LocalTime(7, 30),
    );

    test('holds every column, the icon key as a raw string', () {
      final value = habit(deletedAt: deleted);

      expect(value.id, 'h1');
      expect(value.createdAt, created);
      expect(value.updatedAt, updated);
      expect(value.deletedAt, deleted);
      expect(value.name, 'Ler');
      expect(value.iconKey, 'not-a-known-icon');
      expect(value.scheduleType, 'weekdays');
      expect(value.weekdaysMask, 21);
      expect(value.startDate, LocalDate(2026, 10, 1));
      expect(value.sortOrder, 2);
      expect(value.archivedAt, updated);
      expect(value.reminderTime, const LocalTime(7, 30));
    });

    test('isDeleted follows deletedAt', () {
      expect(habit().isDeleted, isFalse);
      expect(habit(deletedAt: deleted).isDeleted, isTrue);
    });

    test('has value equality and copyWith', () {
      expect(habit(), habit());
      expect(habit().copyWith(name: 'Correr'), isNot(habit()));
      expect(habit().copyWith(reminderTime: null).reminderTime, isNull);
      expect(habit().copyWith(deletedAt: deleted), habit(deletedAt: deleted));
    });
  });

  group('BackupCheckIn', () {
    BackupCheckIn checkIn({DateTime? deletedAt}) => BackupCheckIn(
      id: 'c1',
      createdAt: created,
      updatedAt: updated,
      deletedAt: deletedAt,
      habitId: 'h1',
      date: LocalDate(2026, 10, 14),
      completedAt: created,
    );

    test('holds every column', () {
      final value = checkIn(deletedAt: deleted);

      expect(value.id, 'c1');
      expect(value.createdAt, created);
      expect(value.updatedAt, updated);
      expect(value.deletedAt, deleted);
      expect(value.habitId, 'h1');
      expect(value.date, LocalDate(2026, 10, 14));
      expect(value.completedAt, created);
    });

    test('isDeleted follows deletedAt', () {
      expect(checkIn().isDeleted, isFalse);
      expect(checkIn(deletedAt: deleted).isDeleted, isTrue);
    });

    test('has value equality and copyWith', () {
      expect(checkIn(), checkIn());
      expect(checkIn().copyWith(habitId: 'h2'), isNot(checkIn()));
      expect(
        checkIn().copyWith(deletedAt: deleted),
        checkIn(deletedAt: deleted),
      );
    });
  });

  group('BackupDocument', () {
    test('names the format and its current version', () {
      expect(BackupDocument.formatId, 'habloom-backup');
      expect(BackupDocument.currentVersion, 1);
    });

    test('live counts exclude tombstones; archived habits count', () {
      final document = sampleBackupDocument();

      expect(document.habits, hasLength(5));
      expect(document.checkIns, hasLength(122));
      expect(document.liveHabitCount, 4);
      expect(document.liveCheckInCount, 120);
    });

    test('an empty document counts zero', () {
      final document = BackupDocument(
        exportedAt: sampleExportedAt,
        habits: const [],
        checkIns: const [],
      );

      expect(document.liveHabitCount, 0);
      expect(document.liveCheckInCount, 0);
    });

    test('the file name carries the local date', () {
      expect(
        BackupDocument.fileNameFor(LocalDate(2026, 11, 3)),
        'habloom-backup-2026-11-03.json',
      );
      expect(
        BackupDocument.fileNameFor(LocalDate(2027, 1, 9)),
        'habloom-backup-2027-01-09.json',
      );
    });

    test('has value equality over its lists', () {
      expect(sampleBackupDocument(), sampleBackupDocument());
      expect(
        sampleBackupDocument().copyWith(checkIns: const []),
        isNot(sampleBackupDocument()),
      );
    });
  });
}
