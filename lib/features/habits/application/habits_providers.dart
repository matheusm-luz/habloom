import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/clock_ticker.dart';
import 'package:habloom/core/time/today_provider.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/domain/day_part.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/today_sections.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'habits_providers.g.dart';

/// Every non-deleted habit, active and archived, in the user's order.
@riverpod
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
