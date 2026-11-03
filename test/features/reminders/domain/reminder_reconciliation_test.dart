import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_ids.dart';
import 'package:habloom/features/reminders/domain/reminder_reconciliation.dart';

void main() {
  final today = LocalDate(2026, 11, 3);
  final tomorrow = today.plusDays(1);
  final created = DateTime.utc(2026, 10, 1, 12);

  Habit habit({
    String id = 'h1',
    LocalTime? reminder = LocalTime.defaultReminder,
    bool archived = false,
  }) => Habit(
    id: id,
    name: 'Ler',
    icon: HabitIcon.reading,
    schedule: const DailySchedule(),
    startDate: LocalDate(2026, 10, 1),
    sortOrder: 0,
    createdAt: created,
    updatedAt: created,
    archivedAt: archived ? created : null,
    reminderTime: reminder,
  );

  PlannedReminder planned(
    LocalDate date, {
    String habitId = 'h1',
    LocalTime time = LocalTime.defaultReminder,
    String title = 'Ler',
    ReminderBody body = ReminderBody.normal,
  }) => PlannedReminder(
    habitId: habitId,
    date: date,
    time: time,
    title: title,
    body: body,
  );

  ScheduledReminderRef ref(PlannedReminder reminder, {int? id}) =>
      ScheduledReminderRef(
        id: id ?? reminderId(reminder.habitId, reminder.date),
        payload: reminder.payload,
      );

  ReminderPlanDiff reconcile({
    List<PlannedReminder> desired = const [],
    List<ScheduledReminderRef> pending = const [],
    List<ScheduledReminderRef> shown = const [],
    List<Habit>? habits,
    Map<String, Set<LocalDate>> completed = const {},
    StringHash hash = fnv1a32,
  }) => reconcileReminders(
    desired: desired,
    pending: pending,
    shown: shown,
    habits: habits ?? [habit()],
    completedDates: completed,
    hash: hash,
  );

  List<PlannedReminder> scheduled(ReminderPlanDiff diff) => [
    for (final entry in diff.toSchedule) entry.reminder,
  ];

  group('pending', () {
    test('desired equals pending: nothing to do', () {
      final reminder = planned(tomorrow);
      final diff = reconcile(desired: [reminder], pending: [ref(reminder)]);
      expect(diff.isEmpty, isTrue);
    });

    test('desired but not pending: scheduled under its natural id', () {
      final reminder = planned(tomorrow);
      final diff = reconcile(desired: [reminder]);
      expect(diff.toCancel, isEmpty);
      expect(diff.toSchedule, [
        (id: reminderId('h1', tomorrow), reminder: reminder),
      ]);
    });

    test('pending but not desired: cancelled', () {
      final diff = reconcile(pending: [ref(planned(tomorrow), id: 7)]);
      expect(diff.toCancel, [7]);
      expect(diff.toSchedule, isEmpty);
    });

    for (final (change, updated) in [
      ('time', planned(tomorrow, time: const LocalTime(7, 30))),
      ('name', planned(tomorrow, title: 'Ler 10 páginas')),
      ('body', planned(tomorrow, body: ReminderBody.atRisk)),
    ]) {
      test('a changed $change: cancelled and rescheduled (AC10)', () {
        final diff = reconcile(
          desired: [updated],
          pending: [ref(planned(tomorrow), id: 7)],
        );
        expect(diff.toCancel, [7]);
        expect(scheduled(diff), [updated]);
      });
    }

    test('a malformed payload: cancelled', () {
      final diff = reconcile(
        desired: [planned(tomorrow)],
        pending: [const ScheduledReminderRef(id: 9, payload: null)],
      );
      expect(diff.toCancel, [9]);
      expect(scheduled(diff), [planned(tomorrow)]);
    });

    test('a duplicate for the same habit and date: the extra is cancelled', () {
      final reminder = planned(tomorrow);
      final diff = reconcile(
        desired: [reminder],
        pending: [ref(reminder, id: 1), ref(reminder, id: 2)],
      );
      expect(diff.toCancel, [2]);
      expect(diff.toSchedule, isEmpty);
    });

    test('undo before the time: the date is scheduled again (AC6)', () {
      final reminder = planned(today, time: const LocalTime(21, 0));
      final diff = reconcile(desired: [reminder]);
      expect(scheduled(diff), [reminder]);
    });
  });

  group('shown', () {
    final shownToday = planned(today);

    test('a live, unchecked date stays in the tray', () {
      final diff = reconcile(shown: [ref(shownToday, id: 5)]);
      expect(diff.isEmpty, isTrue);
    });

    test('a date now checked is removed (AC6)', () {
      final diff = reconcile(
        shown: [ref(shownToday, id: 5)],
        completed: {
          'h1': {today},
        },
      );
      expect(diff.toCancel, [5]);
    });

    for (final (state, habits) in [
      ('archived', [habit(archived: true)]),
      ('deleted (absent)', <Habit>[]),
      ('without a reminder', [habit(reminder: null)]),
    ]) {
      test('a habit $state: removed (AC9)', () {
        final diff = reconcile(shown: [ref(shownToday, id: 5)], habits: habits);
        expect(diff.toCancel, [5]);
      });
    }

    test('a malformed payload: removed', () {
      final diff = reconcile(
        shown: [const ScheduledReminderRef(id: 5, payload: null)],
      );
      expect(diff.toCancel, [5]);
    });

    test('a desired reminder already shown is not scheduled again', () {
      final reminder = planned(today, time: const LocalTime(21, 0));
      final diff = reconcile(desired: [reminder], shown: [ref(reminder)]);
      expect(diff.isEmpty, isTrue);
    });
  });

  test('new ids do not clash with ids that stay', () {
    // Every reminder hashes to 41; the one kept pending holds 41.
    final kept = planned(tomorrow);
    final added = planned(tomorrow.plusDays(1));
    final diff = reconcile(
      desired: [kept, added],
      pending: [ref(kept, id: 41)],
      shown: [ref(planned(today), id: 42)],
      hash: (_) => 41,
    );
    expect(diff.toCancel, isEmpty);
    expect(diff.toSchedule, [(id: 43, reminder: added)]);
  });
}
