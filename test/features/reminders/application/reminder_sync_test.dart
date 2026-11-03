import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/checkins/application/check_in_actions.dart';
import 'package:habloom/features/habits/application/habit_actions.dart';
import 'package:habloom/features/habits/application/habit_editor_controller.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/reminders/application/reminder_sync.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_reconciliation.dart';
import 'package:habloom/features/reminders/domain/reminder_scheduler.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/fake_reminders.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeClock clock;
  late FakeReminderScheduler scheduler;
  late ProviderContainer container;
  late int timeZoneRefreshes;
  final mwf = Schedule.fromWeekdays(const {1, 3, 5});

  ProviderContainer containerWith(ReminderScheduler reminders) =>
      ProviderContainer.test(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          ...fakeReminderOverrides(
            scheduler: reminders,
            refreshTimeZone: () async {
              timeZoneRefreshes += 1;
              return false;
            },
          ),
        ],
      );

  setUp(() {
    db = createTestDatabase();
    // Tuesday 2026-11-03 09:00; the horizon is 3 … 16 Nov.
    clock = FakeClock(DateTime(2026, 11, 3, 9));
    scheduler = FakeReminderScheduler();
    timeZoneRefreshes = 0;
    container = containerWith(scheduler);
  });
  tearDown(() => db.close());

  ReminderSync sync() {
    container.listen(reminderSyncProvider, (_, _) {});
    return container.read(reminderSyncProvider.notifier);
  }

  List<(String, LocalDate, LocalTime)> pending() => [
    for (final r in scheduler.pendingReminders) (r.habitId, r.date, r.time),
  ];

  List<(String, LocalDate, LocalTime)> on(
    String habitId,
    List<int> novemberDays,
    LocalTime time,
  ) => [for (final d in novemberDays) (habitId, LocalDate(2026, 11, d), time)];

  Future<Habit> seed({
    Schedule? schedule,
    LocalTime? reminderTime = LocalTime.defaultReminder,
  }) => seedHabit(
    db,
    name: 'Ler',
    schedule: schedule ?? mwf,
    reminderTime: reminderTime,
  );

  Future<HabitEditorController> openEditor(String habitId) {
    final provider = habitEditorControllerProvider(habitId);
    container.listen(provider, (_, _) {});
    return container
        .read(provider.future)
        .then((_) => container.read(provider.notifier));
  }

  test('a Mon/Wed/Fri 08:00 habit gets exactly those dates (AC5)', () async {
    final habit = await seed();
    await sync().resync();
    expect(
      pending(),
      on(habit.id, [4, 6, 9, 11, 13, 16], LocalTime.defaultReminder),
    );
  });

  test('a second resync with no change makes no calls', () async {
    await seed();
    final reminderSync = sync();
    await reminderSync.resync();
    scheduler.calls.clear();

    await reminderSync.resync();
    expect(scheduler.calls, isEmpty);
  });

  test('saving with the reminder off leaves nothing pending (AC2)', () async {
    final habit = await seed();
    await sync().resync();
    expect(pending(), isNotEmpty);

    final editor = await openEditor(habit.id);
    editor.setReminderOn(false);
    await editor.save();

    await eventually(() => scheduler.pendingById.isEmpty);
    expect(scheduler.cancelCalls, hasLength(6));
  });

  test('edited time and schedule are followed (AC10)', () async {
    final habit = await seed();
    await sync().resync();

    final editor = await openEditor(habit.id);
    editor
      ..setReminderTime(const LocalTime(7, 0))
      // Mon/Wed/Fri → Tue/Thu.
      ..toggleWeekday(DateTime.monday)
      ..toggleWeekday(DateTime.wednesday)
      ..toggleWeekday(DateTime.friday)
      ..toggleWeekday(DateTime.tuesday)
      ..toggleWeekday(DateTime.thursday);
    await editor.save();

    // Tuesday 3 Nov is out: 07:00 has passed.
    final expected = on(habit.id, [5, 10, 12], const LocalTime(7, 0));
    await eventually(() => pending().length == expected.length);
    expect(pending(), expected);
  });

  test('runs are serialised and the last uses the latest inputs', () async {
    final gated = _GatedScheduler(scheduler);
    container = containerWith(gated);
    final habit = await seed();
    final reminderSync = sync();

    gated.gate = Completer<void>();
    final first = reminderSync.resync();
    await eventually(() => gated.waiting);

    await container
        .read(habitRepositoryProvider)
        .update(
          habit.id,
          name: habit.name,
          icon: habit.icon,
          schedule: habit.schedule,
          reminderTime: const LocalTime(21, 0),
        );
    final second = reminderSync.resync();
    expect(identical(first, second), isTrue);
    gated.gate!.complete();
    gated.gate = null;
    await second;
    await reminderSync.resync();

    expect(gated.maxInFlight, 1);
    expect(pending().map((p) => p.$3).toSet(), {const LocalTime(21, 0)});
  });

  group('triggers (no direct resync)', () {
    const evening = LocalTime(21, 0);
    final today = LocalDate(2026, 11, 3);

    void resume() => const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(binding.handleAppLifecycleStateChanged);

    bool pendingOn(LocalDate date) =>
        scheduler.pendingReminders.any((r) => r.date == date);

    int? idOn(LocalDate date) => [
      for (final MapEntry(:key, :value) in scheduler.pendingById.entries)
        if (value.date == date) key,
    ].firstOrNull;

    Future<Habit> started({LocalTime time = evening}) async {
      final habit = await seed(
        schedule: const DailySchedule(),
        reminderTime: time,
      );
      sync();
      await eventually(() => scheduler.pendingById.isNotEmpty);
      return habit;
    }

    test('a check-in cancels today; undo brings it back (AC6)', () async {
      final habit = await started();
      expect(pendingOn(today), isTrue);
      final actions = container.read(checkInActionsProvider.notifier);

      await actions.toggle(habit, today);
      await eventually(() => !pendingOn(today));

      await actions.toggle(habit, today);
      await eventually(() => pendingOn(today));
    });

    test('a check-in removes a shown notification (AC6)', () async {
      final habit = await started();
      final id = idOn(today)!;
      scheduler.deliver(id);

      await container
          .read(checkInActionsProvider.notifier)
          .toggle(habit, today);
      await eventually(() => scheduler.shownById.isEmpty);
      expect(scheduler.cancelCalls, contains(CancelCall(id)));
    });

    test('archive and delete clear pending and shown; restore (AC9)', () async {
      final habit = await started();
      scheduler.deliver(idOn(today)!);
      final actions = container.read(habitActionsProvider.notifier);

      await actions.archive(habit.id);
      await eventually(
        () => scheduler.pendingById.isEmpty && scheduler.shownById.isEmpty,
      );

      await actions.restore(habit.id);
      await eventually(() => pendingOn(today.plusDays(1)));

      await actions.delete(habit.id);
      await eventually(() => scheduler.pendingById.isEmpty);
    });

    test('the horizon moves at midnight', () async {
      // 0.2 s before midnight: the midnight timer fires almost at once.
      clock.set(DateTime(2026, 11, 3, 23, 59, 59, 800));
      await started(time: LocalTime.defaultReminder);
      expect(scheduler.pendingReminders.last.date, LocalDate(2026, 11, 16));

      clock.set(DateTime(2026, 11, 4, 0, 0, 1));
      await eventually(
        () => scheduler.pendingReminders.last.date == LocalDate(2026, 11, 17),
      );
    });

    test('resume refreshes the time zone and resyncs (AC12)', () async {
      await started();
      // Once before the first plan, so it is never made in UTC.
      expect(timeZoneRefreshes, 1);
      // A lost schedule (e.g. after a force stop) heals on resume.
      scheduler.pendingById.clear();

      resume();
      await eventually(() => scheduler.pendingById.isNotEmpty);
      expect(timeZoneRefreshes, 2);
    });
  });
}

/// Delegates to a [FakeReminderScheduler]; while [gate] is set, `pending()`
/// waits for it. Records how many runs overlap.
final class _GatedScheduler implements ReminderScheduler {
  new(this._inner);

  final FakeReminderScheduler _inner;
  Completer<void>? gate;
  bool waiting = false;
  int _inFlight = 0;
  int maxInFlight = 0;

  @override
  Future<List<ScheduledReminderRef>> pending() async {
    _inFlight += 1;
    if (_inFlight > maxInFlight) maxInFlight = _inFlight;
    try {
      if (gate case final gate?) {
        waiting = true;
        await gate.future;
      }
      return await _inner.pending();
    } finally {
      _inFlight -= 1;
    }
  }

  @override
  Future<List<ScheduledReminderRef>> shown() => _inner.shown();

  @override
  Future<void> schedule(PlannedReminder reminder, int id) =>
      _inner.schedule(reminder, id);

  @override
  Future<void> cancel(int id) => _inner.cancel(id);
}
