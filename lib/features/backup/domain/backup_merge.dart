import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_records.dart';
import 'package:meta/meta.dart';

/// Every local habit and check-in row, tombstones included.
@immutable
final class BackupSnapshot {
  const new({required this.habits, required this.checkIns});

  final List<BackupHabit> habits;
  final List<BackupCheckIn> checkIns;
}

/// The rows a merge writes and the counts for the success message.
///
/// [checkInWrites] lists rows whose final state is deleted before live ones,
/// so the partial unique index on live (habit, date) never sees two live rows
/// in the middle of the writes.
@immutable
final class BackupMergePlan {
  const new({
    required this.habitWrites,
    required this.checkInWrites,
    required this.habitsChanged,
    required this.checkInsChanged,
  });

  final List<BackupHabit> habitWrites;
  final List<BackupCheckIn> checkInWrites;

  /// File habits inserted or replaced. Renumbering alone does not count.
  final int habitsChanged;

  /// File check-ins inserted or replaced, plus local check-ins soft-deleted
  /// by a collision.
  final int checkInsChanged;

  /// Whether the merge writes nothing.
  bool get isEmpty => habitWrites.isEmpty && checkInWrites.isEmpty;
}

/// Merges [incoming] into [local] by `id`, last write wins by `updatedAt`.
///
/// - An unknown id is inserted; a known one is replaced only when the file's
///   `updatedAt` is strictly newer (a tie keeps the local row). Tombstones
///   are ordinary rows, so a newer deleted row soft-deletes and a newer live
///   row restores. Nothing is ever dropped.
/// - Two live check-ins for one (habit, date) with different ids: the newer
///   `updatedAt` stays live (tie: the local row); the other is written
///   deleted, stamped [now].
/// - Non-deleted habits are renumbered `0..n-1` by (`sortOrder`,
///   `createdAt`, `id`); only habits whose `sortOrder` changes are written,
///   stamped [now].
///
/// A stamp is [now], or 1 ms after the row's own `updatedAt` if that is
/// later (a phone with its clock ahead), so the stamped row always wins
/// against the file on the next merge and a repeated import changes nothing.
BackupMergePlan planMerge({
  required BackupSnapshot local,
  required BackupDocument incoming,
  required DateTime now,
}) {
  DateTime stamp(DateTime updatedAt) => updatedAt.isBefore(now)
      ? now
      : updatedAt.add(const Duration(milliseconds: 1));

  // Habits: last write wins.
  final habits = {for (final h in local.habits) h.id: h};
  final habitWrites = <String, BackupHabit>{};
  for (final file in incoming.habits) {
    final current = habits[file.id];
    if (current == null || file.updatedAt.isAfter(current.updatedAt)) {
      habits[file.id] = habitWrites[file.id] = file;
    }
  }
  final habitsChanged = habitWrites.length;

  // Check-ins: last write wins.
  final checkIns = {for (final c in local.checkIns) c.id: c};
  final checkInWrites = <String, BackupCheckIn>{};
  for (final file in incoming.checkIns) {
    final current = checkIns[file.id];
    if (current == null || file.updatedAt.isAfter(current.updatedAt)) {
      checkIns[file.id] = checkInWrites[file.id] = file;
    }
  }
  final changedCheckIns = checkInWrites.keys.toSet();

  // Live check-in collisions. The file has at most one live row per
  // (habit, date) and so does the database, so a collision is always one
  // row from the file against one local row.
  final liveByDay = <(String, LocalDate), BackupCheckIn>{};
  for (final checkIn in checkIns.values.toList()) {
    if (checkIn.isDeleted) continue;
    final key = (checkIn.habitId, checkIn.date);
    final other = liveByDay[key];
    if (other == null) {
      liveByDay[key] = checkIn;
      continue;
    }
    final otherFromFile = checkInWrites.containsKey(other.id);
    final otherWins =
        other.updatedAt.isAfter(checkIn.updatedAt) ||
        (other.updatedAt == checkIn.updatedAt && !otherFromFile);
    final winner = otherWins ? other : checkIn;
    final loser = otherWins ? checkIn : other;
    final stamped = loser.copyWith(
      deletedAt: stamp(loser.updatedAt),
      updatedAt: stamp(loser.updatedAt),
    );
    liveByDay[key] = winner;
    checkIns[loser.id] = checkInWrites[loser.id] = stamped;
    changedCheckIns.add(loser.id);
  }

  // Habit order.
  final ordered = habits.values.where((h) => !h.isDeleted).toList()
    ..sort((a, b) {
      final bySort = a.sortOrder.compareTo(b.sortOrder);
      if (bySort != 0) return bySort;
      final byCreated = a.createdAt.compareTo(b.createdAt);
      if (byCreated != 0) return byCreated;
      return a.id.compareTo(b.id);
    });
  for (final (index, habit) in ordered.indexed) {
    if (habit.sortOrder == index) continue;
    habitWrites[habit.id] = habit.copyWith(
      sortOrder: index,
      updatedAt: stamp(habit.updatedAt),
    );
  }

  final writes = checkInWrites.values;
  return BackupMergePlan(
    habitWrites: habitWrites.values.toList(),
    checkInWrites: [
      ...writes.where((c) => c.isDeleted),
      ...writes.where((c) => !c.isDeleted),
    ],
    habitsChanged: habitsChanged,
    checkInsChanged: changedCheckIns.length,
  );
}
