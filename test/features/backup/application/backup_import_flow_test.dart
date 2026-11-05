import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/agenda/application/agenda_providers.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/backup/application/backup_controller.dart';
import 'package:habloom/features/backup/domain/backup_codec.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/metrics/application/metrics_providers.dart';
import 'package:habloom/features/reminders/application/reminder_sync.dart';
import 'package:habloom/features/reminders/domain/reminder_planner.dart';
import 'package:habloom/features/streaks/domain/streak_calculator.dart';

import '../../../helpers/backup_fixtures.dart';
import '../../../helpers/fake_backup_files.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/fake_reminders.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeClock clock;
  late FakeReminderScheduler scheduler;
  late FakeBackupFiles files;
  late ProviderContainer container;

  // Tuesday 2026-11-03 06:00 local: today's 07:30 reminder is still ahead.
  final now = DateTime(2026, 11, 3, 6);
  final today = LocalDate(2026, 11, 3);
  final start = LocalDate(2026, 10, 1);
  // Checked every day from 2026-10-20 to 2026-11-02 (14 days).
  final checkedDays = [
    for (var d = 0; d < 14; d++) LocalDate(2026, 10, 20).plusDays(d),
  ];

  /// One daily habit with a 07:30 reminder and 14 checked days, plus a
  /// deleted habit that also had a reminder.
  BackupDocument fixture() => BackupDocument(
    exportedAt: DateTime.utc(2026, 11, 2, 23),
    habits: [
      backupHabit(id: 'read', reminderTime: const LocalTime(7, 30)),
      backupHabit(
        id: 'gone',
        name: 'Correr',
        sortOrder: 1,
        reminderTime: const LocalTime(7, 30),
        deletedAt: DateTime.utc(2026, 10, 25),
        updatedAt: DateTime.utc(2026, 10, 25),
      ),
    ],
    checkIns: [
      for (final (i, day) in checkedDays.indexed)
        backupCheckIn(id: 'c$i', habitId: 'read', date: day),
    ],
  );

  setUp(() {
    db = createTestDatabase();
    clock = FakeClock(now);
    scheduler = FakeReminderScheduler();
    files = FakeBackupFiles();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        ...fakeReminderOverrides(scheduler: scheduler),
        ...fakeBackupOverrides(files: files),
      ],
    );
  });
  tearDown(() => db.close());

  test('an import on an empty app shows up everywhere without a restart '
      '(AC10, AC11)', () async {
    // Everything is listened before the import, as the open tabs are.
    container
      ..listen(todayBoardProvider, (_, _) {})
      ..listen(habitDetailProvider('read'), (_, _) {})
      ..listen(agendaPageProvider, (_, _) {})
      ..listen(metricsBoardProvider, (_, _) {})
      ..listen(reminderSyncProvider, (_, _) {});
    expect(
      (await waitForData(container, todayBoardProvider, (_) => true)).scheduled,
      isEmpty,
    );
    expect(scheduler.pendingReminders, isEmpty);

    files.pickText(BackupCodec.encode(fixture()));
    final controller = container.read(backupControllerProvider.notifier);
    final ready = await controller.prepareImport() as ImportReady;
    expect(
      await controller.confirmImport(ready.document),
      const ImportMerged(habitsChanged: 2, checkInsChanged: 14),
    );

    final expectedStreak = StreakCalculator.compute(
      startDate: start,
      isScheduled: (_) => true,
      completedDates: checkedDays.toSet(),
      today: today,
    );
    expect(expectedStreak.streak, 14);

    // Today.
    final board = await waitForData(
      container,
      todayBoardProvider,
      (b) => b.scheduled.isNotEmpty,
    );
    expect(board.scheduled.single.habit.id, 'read');
    expect(board.scheduled.single.doneToday, isFalse);
    expect(board.scheduled.single.streak, expectedStreak);

    // Habit detail.
    final detail = await waitForData(
      container,
      habitDetailProvider('read'),
      (d) => d != null,
    );
    expect(detail!.streak, expectedStreak);
    expect(detail.habit.reminderTime, const LocalTime(7, 30));

    // Agenda: the imported days bloom.
    final page = await waitForData(
      container,
      agendaPageProvider,
      (p) => p.hasHabits,
    );
    final yesterday = page.cells.firstWhere(
      (cell) => cell?.date == LocalDate(2026, 11, 2),
    );
    expect(yesterday!.level, GardenLevel.flower);
    final todayCell = page.cells.firstWhere((cell) => cell?.date == today);
    expect(todayCell!.progress.done, 0);

    // Metrics.
    final metrics = await waitForData(
      container,
      metricsBoardProvider,
      (m) => m.hasHabits,
    );
    expect(metrics.rows, hasLength(1));

    // Reminders: exactly what planReminders gives for the merged habits;
    // the deleted habit has none.
    final expected = planReminders(
      habits: [board.scheduled.single.habit],
      completedDates: {'read': checkedDays.toSet()},
      now: now,
    );
    expect(expected, isNotEmpty);
    await eventually(
      () => scheduler.pendingReminders.length == expected.length,
    );
    expect(scheduler.pendingReminders, expected);
    expect(
      scheduler.pendingReminders.where((r) => r.habitId == 'gone'),
      isEmpty,
    );
  });
}
