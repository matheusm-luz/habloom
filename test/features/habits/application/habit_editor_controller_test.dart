import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/application/habit_editor_controller.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_draft.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = createTestDatabase();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(FixedClock(DateTime(2026, 10, 15, 9))),
      ],
    );
  });
  tearDown(() => db.close());

  /// Opens the controller for [habitId] and keeps it alive for the test.
  Future<HabitEditorController> open([String? habitId]) {
    final provider = habitEditorControllerProvider(habitId);
    container.listen(provider, (_, _) {});
    return container
        .read(provider.future)
        .then((_) => container.read(provider.notifier));
  }

  HabitEditorState stateOf([String? habitId]) =>
      container.read(habitEditorControllerProvider(habitId)).requireValue;

  Future<List<Habit>> allHabits() =>
      container.read(habitRepositoryProvider).watchAll().first;

  group('new habit', () {
    test('starts from the initial draft, clean and not savable', () async {
      await open();
      final state = stateOf();
      expect(state.draft, HabitDraft.initial());
      expect(state.isNew, isTrue);
      expect(state.isDirty, isFalse);
      expect(state.canSave, isFalse);
      expect(state.showNameError, isFalse);
      expect(state.showWeekdaysError, isFalse);
    });

    test(
      'setName marks the name touched; the error shows only when blank',
      () async {
        final controller = await open();
        controller.setName('Ler');
        expect(stateOf().nameTouched, isTrue);
        expect(stateOf().showNameError, isFalse);
        expect(stateOf().canSave, isTrue);

        controller.setName('   ');
        expect(stateOf().showNameError, isTrue);
        expect(stateOf().canSave, isFalse);
      },
    );

    test(
      'setSpecific keeps the current selection (all 7 from daily)',
      () async {
        final controller = await open();
        controller.setSpecific();
        expect(stateOf().draft.mode, ScheduleMode.specific);
        expect(stateOf().draft.weekdays, {1, 2, 3, 4, 5, 6, 7});
      },
    );

    test(
      'toggleWeekday in daily mode switches to specific without that day',
      () async {
        final controller = await open();
        controller.toggleWeekday(DateTime.wednesday);
        expect(stateOf().draft.mode, ScheduleMode.specific);
        expect(stateOf().draft.weekdays, {1, 2, 4, 5, 6, 7});
      },
    );

    test('setDaily selects every day again', () async {
      final controller = await open();
      controller
        ..toggleWeekday(1)
        ..toggleWeekday(2)
        ..setDaily();
      expect(stateOf().draft.mode, ScheduleMode.daily);
      expect(stateOf().draft.weekdays, {1, 2, 3, 4, 5, 6, 7});
    });

    test(
      'no day selected shows the weekdays error and blocks saving',
      () async {
        final controller = await open();
        controller
          ..setName('Ler')
          ..setSpecific();
        for (var day = 1; day <= 7; day++) {
          controller.toggleWeekday(day);
        }
        expect(stateOf().draft.weekdays, isEmpty);
        expect(stateOf().showWeekdaysError, isTrue);
        expect(stateOf().canSave, isFalse);
        await expectLater(controller.save(), throwsStateError);
      },
    );

    test('isDirty compares with the initial draft', () async {
      final controller = await open();
      controller.selectIcon(HabitIcon.reading);
      expect(stateOf().isDirty, isTrue);
      controller.selectIcon(HabitIcon.defaultIcon);
      expect(stateOf().isDirty, isFalse);
    });

    test('save creates the habit starting today with a trimmed name', () async {
      final controller = await open();
      controller
        ..setName('  Ler  ')
        ..selectIcon(HabitIcon.reading);
      await controller.save();

      final habit = (await allHabits()).single;
      expect(habit.name, 'Ler');
      expect(habit.icon, HabitIcon.reading);
      expect(habit.startDate, LocalDate(2026, 10, 15));
      expect(habit.schedule, const DailySchedule());
      expect(stateOf().isDirty, isFalse);
    });

    test('save with all 7 days selected stores a daily schedule', () async {
      final controller = await open();
      controller
        ..setName('Ler')
        ..toggleWeekday(1)
        ..toggleWeekday(1);
      expect(stateOf().draft.mode, ScheduleMode.specific);
      await controller.save();
      expect((await allHabits()).single.schedule, isA<DailySchedule>());
    });
  });

  group('edit habit', () {
    test('loads the habit into the draft', () async {
      final habit = await seedHabit(
        db,
        name: 'Ler',
        icon: HabitIcon.reading,
        schedule: Schedule.fromWeekdays(const {1, 3, 5}),
      );
      await open(habit.id);
      final state = stateOf(habit.id);
      expect(state.isNew, isFalse);
      expect(state.isArchived, isFalse);
      expect(state.isDirty, isFalse);
      expect(state.draft.name, 'Ler');
      expect(state.draft.mode, ScheduleMode.specific);
      expect(state.draft.weekdays, {1, 3, 5});
    });

    test('isArchived reflects an archived habit', () async {
      final habit = await seedHabit(db, name: 'Ler', archived: true);
      await open(habit.id);
      expect(stateOf(habit.id).isArchived, isTrue);
    });

    test('save updates the habit', () async {
      final habit = await seedHabit(db, name: 'Ler');
      final controller = await open(habit.id);
      controller
        ..setName('Ler 10 páginas ')
        ..selectIcon(HabitIcon.study)
        ..toggleWeekday(DateTime.sunday);
      await controller.save();

      final updated = (await allHabits()).single;
      expect(updated.id, habit.id);
      expect(updated.name, 'Ler 10 páginas');
      expect(updated.icon, HabitIcon.study);
      expect(updated.schedule, Schedule.fromWeekdays(const {1, 2, 3, 4, 5, 6}));
      expect(updated.startDate, habit.startDate);
      expect(stateOf(habit.id).isDirty, isFalse);
    });

    test('an unknown id is an error', () async {
      final provider = habitEditorControllerProvider('missing');
      container.listen(provider, (_, _) {});
      await expectLater(container.read(provider.future), throwsStateError);
    });
  });

  group('reminder', () {
    const morning = LocalTime(7, 30);

    test('a new habit starts with the reminder off', () async {
      await open();
      expect(stateOf().draft.reminderOn, isFalse);
      expect(stateOf().draft.toReminder(), isNull);
    });

    test('turning it on gives 08:00', () async {
      (await open()).setReminderOn(true);
      expect(stateOf().draft.toReminder(), LocalTime.defaultReminder);
    });

    test('07:30 is saved and the edit form reopens on with it', () async {
      (await open())
        ..setName('Ler')
        ..setReminderOn(true)
        ..setReminderTime(morning);
      await container.read(habitEditorControllerProvider(null).notifier).save();
      final habit = (await allHabits()).single;
      expect(habit.reminderTime, morning);

      await open(habit.id);
      expect(stateOf(habit.id).draft.reminderOn, isTrue);
      expect(stateOf(habit.id).draft.reminderTime, morning);
    });

    test('turning it off and saving clears the reminder', () async {
      final habit = await seedHabit(db, name: 'Ler', reminderTime: morning);
      final controller = await open(habit.id);
      controller.setReminderOn(false);
      await controller.save();
      expect((await allHabits()).single.reminderTime, isNull);
    });

    test('changing only the reminder makes the form dirty', () async {
      final habit = await seedHabit(db, name: 'Ler', reminderTime: morning);
      final controller = await open(habit.id);
      expect(stateOf(habit.id).isDirty, isFalse);
      controller.setReminderTime(const LocalTime(7, 45));
      expect(stateOf(habit.id).isDirty, isTrue);
      controller.setReminderTime(morning);
      expect(stateOf(habit.id).isDirty, isFalse);
      controller.setReminderOn(false);
      expect(stateOf(habit.id).isDirty, isTrue);
    });
  });
}
