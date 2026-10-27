import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/application/check_in_repository_provider.dart';
import 'package:habloom/features/checkins/domain/check_in_window.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'check_in_actions.g.dart';

/// Check-in commands. Kept alive so an awaited write is not cut short by
/// disposal.
@Riverpod(keepAlive: true)
class CheckInActions extends _$CheckInActions {
  @override
  void build() {}

  /// Toggles [habit] on the clock's date at the time of the call, so a tap
  /// after midnight applies to the new day. Returns the new state.
  Future<bool> toggleToday(Habit habit) =>
      toggle(habit, ref.read(clockProvider).today());

  /// Toggles [habit] on [date] and returns the new state. Throws a
  /// [CheckInNotEditableException] when [date] is outside [CheckInWindow].
  Future<bool> toggle(Habit habit, LocalDate date) async {
    final today = ref.read(clockProvider).today();
    if (!CheckInWindow.canEdit(habit: habit, date: date, today: today)) {
      throw CheckInNotEditableException(habit.id, date);
    }
    return await ref.read(checkInRepositoryProvider).toggle(habit.id, date);
  }
}
