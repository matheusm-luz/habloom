import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/domain/reorder.dart';
import 'package:habloom/features/habits/domain/today_sections.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'habit_actions.g.dart';

/// Habit commands used from Today and the habit form.
@Riverpod(keepAlive: true)
class HabitActions extends _$HabitActions {
  @override
  void build() {}

  Future<void> archive(String id) =>
      ref.read(habitRepositoryProvider).archive(id);

  Future<void> restore(String id) =>
      ref.read(habitRepositoryProvider).restore(id);

  /// Soft-deletes the habit.
  Future<void> delete(String id) =>
      ref.read(habitRepositoryProvider).softDelete(id);

  /// Moves the habit at [from] in today's "Seus hábitos" list; [to] follows
  /// `SliverReorderableList.onReorder` (see [reorderWithinVisible]). Habits
  /// not shown today keep their relative order.
  ///
  /// Today's list is rebuilt from the stored habits and the clock, the same
  /// sources Today reads. (Awaiting `todayProvider` here would hang: Riverpod
  /// pauses providers that nothing listens to.)
  Future<void> reorderToday(int from, int to) async {
    final repository = ref.read(habitRepositoryProvider);
    final habits = await repository.getAll();
    final today = ref.read(clockProvider).today();
    final visible = TodaySections.from(habits, today).scheduled;
    await repository.saveOrder(
      reorderWithinVisible(
        fullOrder: [for (final h in habits) h.id],
        visibleOrder: [for (final h in visible) h.id],
        from: from,
        to: to,
      ),
    );
  }
}
