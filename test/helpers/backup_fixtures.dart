import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_records.dart';

/// The `exportedAt` of [sampleBackupDocument]: 2026-11-03 09:00 in UTC−3.
final sampleExportedAt = DateTime.utc(2026, 11, 3, 12);

/// The instant backup fixture rows are created and updated at by default.
final backupFixtureTime = DateTime.utc(2026, 10, 1, 11);

/// A live, active, daily backup habit; override any column.
BackupHabit backupHabit({
  required String id,
  String name = 'Ler',
  String iconKey = 'reading',
  String scheduleType = 'daily',
  int weekdaysMask = 127,
  LocalDate? startDate,
  int sortOrder = 0,
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? deletedAt,
  DateTime? archivedAt,
  LocalTime? reminderTime,
}) => BackupHabit(
  id: id,
  createdAt: createdAt ?? backupFixtureTime,
  updatedAt: updatedAt ?? createdAt ?? backupFixtureTime,
  deletedAt: deletedAt,
  name: name,
  iconKey: iconKey,
  scheduleType: scheduleType,
  weekdaysMask: weekdaysMask,
  startDate: startDate ?? LocalDate(2026, 10, 1),
  sortOrder: sortOrder,
  archivedAt: archivedAt,
  reminderTime: reminderTime,
);

/// A live backup check-in of [habitId] on [date]; override any column.
BackupCheckIn backupCheckIn({
  required String id,
  required String habitId,
  required LocalDate date,
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? deletedAt,
  DateTime? completedAt,
}) => BackupCheckIn(
  id: id,
  createdAt: createdAt ?? backupFixtureTime,
  updatedAt: updatedAt ?? createdAt ?? backupFixtureTime,
  deletedAt: deletedAt,
  habitId: habitId,
  date: date,
  completedAt: completedAt ?? createdAt ?? backupFixtureTime,
);

/// The default sample backup (tasks.md): 3 active habits, 1 archived and 1
/// deleted (4 non-deleted), 120 live check-ins (30 per non-deleted habit,
/// 2026-10-01 to 2026-10-30) and 2 soft-deleted ones.
///
/// The habits are `habit-1` to `habit-5`, in that order; `habit-4` is
/// archived and `habit-5` deleted. Non-deleted habits have `sortOrder`
/// `0..3`, so the document is consistent as a real export would be.
BackupDocument sampleBackupDocument() {
  final removed = DateTime.utc(2026, 10, 20, 11);
  final habits = [
    backupHabit(id: 'habit-1', reminderTime: const LocalTime(7, 30)),
    backupHabit(
      id: 'habit-2',
      name: 'Correr',
      iconKey: 'running',
      scheduleType: 'weekdays',
      weekdaysMask: 21,
      sortOrder: 1,
    ),
    backupHabit(
      id: 'habit-3',
      name: 'Meditar',
      iconKey: 'unknown-icon',
      sortOrder: 2,
    ),
    backupHabit(
      id: 'habit-4',
      name: 'Beber água',
      sortOrder: 3,
      archivedAt: removed,
      updatedAt: removed,
    ),
    backupHabit(
      id: 'habit-5',
      name: 'Escrever',
      sortOrder: 4,
      deletedAt: removed,
      updatedAt: removed,
    ),
  ];
  final checkIns = [
    for (var h = 1; h <= 4; h++)
      for (var day = 1; day <= 30; day++)
        backupCheckIn(
          id: 'check-$h-$day',
          habitId: 'habit-$h',
          date: LocalDate(2026, 10, day),
          createdAt: DateTime.utc(2026, 10, day, 22),
        ),
    // A day checked and un-checked; a live row exists for the same date.
    backupCheckIn(
      id: 'check-1-old',
      habitId: 'habit-1',
      date: LocalDate(2026, 10, 1),
      deletedAt: removed,
      updatedAt: removed,
    ),
    // A check-in of the deleted habit.
    backupCheckIn(
      id: 'check-5-1',
      habitId: 'habit-5',
      date: LocalDate(2026, 10, 2),
      deletedAt: removed,
      updatedAt: removed,
    ),
  ];
  return BackupDocument(
    exportedAt: sampleExportedAt,
    habits: habits,
    checkIns: checkIns,
  );
}
