import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/clock_ticker.dart';
import 'package:habloom/core/time/today_provider.dart';
// Today shows check-ins; reading another feature's `application/` is allowed
// (AGENTS.md rule 4).
import 'package:habloom/features/checkins/application/check_ins_providers.dart';
import 'package:habloom/features/checkins/domain/check_in_window.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/domain/day_part.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_detail.dart';
import 'package:habloom/features/habits/domain/today_board.dart';
import 'package:habloom/features/habits/domain/today_sections.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'habits_providers.g.dart';

/// Every non-deleted habit, active and archived, in the user's order.
///
/// Kept alive: the reminder sync (kept alive) follows the habits for the
/// whole session, so they never go idle anyway.
@Riverpod(keepAlive: true)
Stream<List<Habit>> habits(Ref ref) =>
    ref.watch(habitRepositoryProvider).watchAll();

/// The habits split for today. Re-evaluated when the habits or the date
/// change; while it refreshes, the previous value stays available.
@riverpod
Future<TodaySections> todaySections(Ref ref) async {
  final habits = await ref.watch(habitsProvider.future);
  final today = await ref.watch(todayProvider.future);
  return TodaySections.from(habits, today);
}

/// Today's sections with each scheduled habit's check-in state and streak,
/// and the day's progress. Re-evaluated when habits, check-ins or the date
/// change; while it refreshes, the previous value stays available.
@riverpod
Future<TodayBoard> todayBoard(Ref ref) async {
  final sections = await ref.watch(todaySectionsProvider.future);
  final completed = await ref.watch(completedDatesProvider.future);
  final today = await ref.watch(todayProvider.future);
  return TodayBoard.from(sections, completed, today);
}

/// The part of the day for the greeting, re-emitted at each boundary
/// (05:00, 12:00, 18:00, 00:00).
@riverpod
Stream<DayPart> dayPart(Ref ref) => clockTicks(
  ref.watch(clockProvider),
  nextDayPartBoundary,
).map((now) => DayPart.at(now.toLocal())).distinct();

/// The habit with [id], or `null` once it is deleted or if it never existed.
@riverpod
Stream<Habit?> habit(Ref ref, String id) =>
    ref.watch(habitRepositoryProvider).watchById(id);

/// The Habit detail of [id] for today, or `null` once the habit is deleted
/// or if it never existed. Re-evaluated when the habit, check-ins or the date
/// change; while it refreshes, the previous value stays available.
@riverpod
Future<HabitDetail?> habitDetail(Ref ref, String id) async {
  final habit = await ref.watch(habitProvider(id).future);
  final completed = await ref.watch(completedDatesProvider.future);
  final today = await ref.watch(todayProvider.future);
  if (habit == null) return null;
  return HabitDetail.from(
    habit,
    completed[id] ?? const {},
    today,
    editableDates: CheckInWindow.editableDates(habit: habit, today: today),
  );
}
