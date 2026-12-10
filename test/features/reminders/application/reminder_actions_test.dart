import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/reminders/application/reminder_actions.dart';
import 'package:habloom/features/reminders/application/reminder_sync.dart';
import 'package:habloom/features/reminders/data/reminder_payload.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/fake_reminders.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeReminderScheduler scheduler;
  late ProviderContainer container;
  // Tuesday 2026-11-03 09:00.
  final clock = FakeClock(DateTime(2026, 11, 3, 9));
  final today = LocalDate(2026, 11, 3);

  setUp(() {
    db = createTestDatabase();
    scheduler = FakeReminderScheduler();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        ...fakeReminderOverrides(scheduler: scheduler),
      ],
    );
  });
  tearDown(() => db.close());

  ReminderActions actions() => container.read(reminderActionsProvider.notifier);

  String payloadFor(String habitId, LocalDate date) =>
      ReminderPayloadCodec.encode(
        ReminderPayload(habitId: habitId, date: date, fingerprint: 'f'),
        zone: 'UTC',
      );

  Future<List<CheckInRow>> rows() => db.select(db.checkIns).get();

  Future<Habit> seed({bool archived = false}) => seedHabit(
    db,
    name: 'Ler',
    archived: archived,
    reminderTime: const LocalTime(21, 0),
  );

  group('markDone (AC7, AC8)', () {
    test('today: records the check-in and removes the shown one', () async {
      final habit = await seed();
      container.listen(reminderSyncProvider, (_, _) {});
      await container.read(reminderSyncProvider.notifier).resync();
      final id = scheduler.pendingById.entries
          .firstWhere((e) => e.value.date == today)
          .key;
      scheduler.deliver(id);

      expect(await actions().markDone(payloadFor(habit.id, today)), isTrue);
      final row = (await rows()).single;
      expect((row.habitId, row.date, row.deletedAt), (habit.id, today, null));
      expect(scheduler.shownById, isEmpty);
    });

    test('today − 7 is still recorded', () async {
      final habit = await seed();
      final date = today.minusDays(7);
      expect(await actions().markDone(payloadFor(habit.id, date)), isTrue);
      expect((await rows()).single.date, date);
    });

    for (final (description, makePayload) in [
      (
        'today − 8 (outside the window)',
        (Habit h) => payloadFor(h.id, today.minusDays(8)),
      ),
      ('a deleted or unknown habit', (Habit h) => payloadFor('gone', today)),
      ('a malformed payload', (Habit h) => '{"habitId":'),
      ('no payload', (Habit h) => null),
    ]) {
      test('$description: no write, no throw', () async {
        final habit = await seed();
        expect(await actions().markDone(makePayload(habit)), isFalse);
        expect(await rows(), isEmpty);
      });
    }

    test('an archived habit: no write', () async {
      final habit = await seed(archived: true);
      expect(await actions().markDone(payloadFor(habit.id, today)), isFalse);
      expect(await rows(), isEmpty);
    });

    test('already checked: nothing changes', () async {
      final habit = await seed();
      await actions().markDone(payloadFor(habit.id, today));
      final before = (await rows()).single;
      clock.advance(const Duration(minutes: 5));

      expect(await actions().markDone(payloadFor(habit.id, today)), isFalse);
      expect((await rows()).single, before);
    });
  });

  group('handleResponse (AC13)', () {
    test('the mark_done action records the check-in', () async {
      final habit = await seed();
      await actions().handleResponse(
        actionId: 'mark_done',
        payload: payloadFor(habit.id, today),
      );
      expect(await rows(), hasLength(1));
    });

    test('a body tap asks for Today and writes nothing', () async {
      final habit = await seed();
      final requests = <void>[];
      final sub = container
          .read(openTodayRequestsProvider)
          .stream
          .listen(requests.add);
      addTearDown(sub.cancel);

      await actions().handleResponse(
        actionId: null,
        payload: payloadFor(habit.id, today),
      );
      await pumpEventQueue();
      expect(requests, hasLength(1));
      expect(await rows(), isEmpty);
    });
  });
}
