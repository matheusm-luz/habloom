import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/features/backup/domain/backup_records.dart';

/// [row] as a backup record, every column kept as stored.
BackupHabit backupHabitFromRow(HabitRow row) => BackupHabit(
  id: row.id,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
  name: row.name,
  iconKey: row.iconKey,
  scheduleType: row.scheduleType,
  weekdaysMask: row.weekdaysMask,
  startDate: row.startDate,
  sortOrder: row.sortOrder,
  archivedAt: row.archivedAt,
  reminderTime: row.reminderTime,
);

/// [habit] as a `habits` row.
HabitRow habitRowFromBackup(BackupHabit habit) => HabitRow(
  id: habit.id,
  createdAt: habit.createdAt,
  updatedAt: habit.updatedAt,
  deletedAt: habit.deletedAt,
  name: habit.name,
  iconKey: habit.iconKey,
  scheduleType: habit.scheduleType,
  weekdaysMask: habit.weekdaysMask,
  startDate: habit.startDate,
  sortOrder: habit.sortOrder,
  archivedAt: habit.archivedAt,
  reminderTime: habit.reminderTime,
);

/// [row] as a backup record, every column kept as stored.
BackupCheckIn backupCheckInFromRow(CheckInRow row) => BackupCheckIn(
  id: row.id,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
  habitId: row.habitId,
  date: row.date,
  completedAt: row.completedAt,
);

/// [checkIn] as a `check_ins` row.
CheckInRow checkInRowFromBackup(BackupCheckIn checkIn) => CheckInRow(
  id: checkIn.id,
  createdAt: checkIn.createdAt,
  updatedAt: checkIn.updatedAt,
  deletedAt: checkIn.deletedAt,
  habitId: checkIn.habitId,
  date: checkIn.date,
  completedAt: checkIn.completedAt,
);
