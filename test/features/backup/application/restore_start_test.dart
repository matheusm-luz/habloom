import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/settings/app_settings_providers.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/backup/application/backup_providers.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/reminders/application/reminder_sync.dart';
import 'package:habloom/features/reminders/domain/reminder_planner.dart';

import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/fake_reminders.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

/// After an Android Auto Backup restore (or a device transfer) the app
/// starts on a database file it did not write, with no notifications
/// scheduled (spec 007, AC14).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a restored database file opens with its data and reminders are '
      're-planned on start', () async {
    final dir = await Directory.systemTemp.createTemp('habloom_restore');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/habloom.sqlite');
    // Tuesday 2026-11-03 06:00 local.
    final clock = FakeClock(DateTime(2026, 11, 3, 6));

    // The old phone: a habit with a reminder, its check-ins, an export date.
    final oldDb = createFileTestDatabase(file);
    final habit = await seedHabit(
      oldDb,
      name: 'Ler',
      reminderTime: const LocalTime(7, 30),
    );
    final days = [LocalDate(2026, 11, 1), LocalDate(2026, 11, 2)];
    await seedCheckIns(oldDb, habit, days);
    final old = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(oldDb),
        clockProvider.overrideWithValue(clock),
      ],
    );
    await old
        .read(appSettingsStoreProvider)
        .write(
          lastExportSettingKey,
          encodeLastExport(DateTime.utc(2026, 11, 2, 12)),
        );
    old.dispose();
    await oldDb.close();

    // The new phone: the same file, nothing scheduled yet.
    final newDb = createFileTestDatabase(file);
    addTearDown(newDb.close);
    final scheduler = FakeReminderScheduler();
    final container =
        ProviderContainer.test(
            overrides: [
              appDatabaseProvider.overrideWithValue(newDb),
              clockProvider.overrideWithValue(clock),
              ...fakeReminderOverrides(scheduler: scheduler),
              ...fakeBackupOverrides(),
            ],
          )
          // As HabloomApp does on start.
          ..listen(reminderSyncProvider, (_, _) {});

    final habits = await waitForData(
      container,
      habitsProvider,
      (h) => h.isNotEmpty,
    );
    expect(habits.single.id, habit.id);
    expect(habits.single.reminderTime, const LocalTime(7, 30));
    final board = await waitForData(
      container,
      todayBoardProvider,
      (b) => b.scheduled.isNotEmpty,
    );
    expect(board.scheduled.single.streak.streak, 2);
    expect(
      await waitForData(container, lastExportProvider, (v) => v != null),
      DateTime.utc(2026, 11, 2, 12),
    );

    final expected = planReminders(
      habits: habits,
      completedDates: {habit.id: days.toSet()},
      now: clock.now(),
    );
    expect(expected, isNotEmpty);
    await eventually(
      () => scheduler.pendingReminders.length == expected.length,
    );
    expect(scheduler.pendingReminders, expected);
  });
}
