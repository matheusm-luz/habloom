import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/domain/check_in.dart';

/// Stores check-ins. Implementations set ids and timestamps themselves.
///
/// There is at most one live (not soft-deleted) check-in per habit and date.
abstract interface class CheckInRepository {
  /// The live check-ins of every habit. Emits again after each write.
  Stream<List<CheckIn>> watchAll();

  /// Flips whether [habitId] is done on [date] and returns the new state:
  /// `true` when it is now checked.
  ///
  /// Un-checking soft-deletes the live check-in. Checking restores the most
  /// recently soft-deleted check-in for (habit, date) when there is one, and
  /// inserts a new one otherwise. Runs in one transaction. Callers check the
  /// edit window (`CheckInWindow`) first.
  Future<bool> toggle(String habitId, LocalDate date);
}
