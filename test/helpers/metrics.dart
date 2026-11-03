import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_habit_list_card.dart';
import 'package:habloom/features/metrics/domain/tracked_habit.dart';

import 'pump_app.dart';

/// Taps the Métricas tab and waits for it to settle.
Future<void> openMetrics(
  WidgetTester tester, {
  String label = 'Métricas',
}) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await settle(tester);
}

/// The Metrics "Por hábito" row of the habit named [name].
Finder findHabitRow(String name) => find.byWidgetPredicate(
  (w) => w is MetricsHabitRowTile && w.row.habit.name == name,
);

/// A [TrackedHabit] that counts every day from [start] (2026-01-01 by
/// default) up to, not including, [until].
TrackedHabit trackedDaily(
  String id, {
  Set<LocalDate> completed = const {},
  LocalDate? start,
  LocalDate? until,
}) {
  final first = start ?? LocalDate(2026, 1, 1);
  return TrackedHabit(
    id: id,
    countsOn: (date) =>
        !date.isBefore(first) && (until == null || date.isBefore(until)),
    completedDates: completed,
  );
}

/// A [TrackedHabit] that counts on the ISO [weekdays] from [start]
/// (2026-01-01 by default).
TrackedHabit trackedOn(
  String id,
  Set<int> weekdays, {
  Set<LocalDate> completed = const {},
  LocalDate? start,
}) {
  final first = start ?? LocalDate(2026, 1, 1);
  return TrackedHabit(
    id: id,
    countsOn: (date) =>
        !date.isBefore(first) && weekdays.contains(date.weekday),
    completedDates: completed,
  );
}
