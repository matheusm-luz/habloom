import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/domain/habit_draft.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/habit_name.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'habit_editor_controller.freezed.dart';
part 'habit_editor_controller.g.dart';

/// The state of the New / Edit habit form.
@freezed
abstract class HabitEditorState with _$HabitEditorState {
  const factory({
    /// The values the form opened with (or last saved).
    required HabitDraft initial,
    required HabitDraft draft,

    /// Whether the user has edited the name field.
    required bool nameTouched,
    required bool isArchived,
    required bool isNew,
  }) = _HabitEditorState;

  const new _();

  /// Whether there are unsaved changes.
  bool get isDirty => draft != initial;

  bool get canSave => draft.isValid;

  /// The name error shows only once the field was edited and is blank.
  bool get showNameError => nameTouched && !draft.nameIsValid;

  bool get showWeekdaysError => !draft.weekdaysAreValid;
}

/// Holds the form draft for a new habit (`habitId == null`) or for editing
/// the habit [habitId], and saves it.
@riverpod
class HabitEditorController extends _$HabitEditorController {
  static const _allDays = {1, 2, 3, 4, 5, 6, 7};

  @override
  Future<HabitEditorState> build(String? habitId) async {
    if (habitId == null) {
      final draft = HabitDraft.initial();
      return HabitEditorState(
        initial: draft,
        draft: draft,
        nameTouched: false,
        isArchived: false,
        isNew: true,
      );
    }
    // Read once: the draft must not reset when the habit changes in the DB.
    final habit = await ref.read(habitRepositoryProvider).getById(habitId);
    if (habit == null) throw StateError('No habit with id $habitId');
    final draft = HabitDraft.fromHabit(habit);
    return HabitEditorState(
      initial: draft,
      draft: draft,
      nameTouched: false,
      isArchived: habit.isArchived,
      isNew: false,
    );
  }

  void setName(String name) => _update(
    (s) => s.copyWith(draft: s.draft.copyWith(name: name), nameTouched: true),
  );

  void selectIcon(HabitIcon icon) =>
      _update((s) => s.copyWith(draft: s.draft.copyWith(icon: icon)));

  /// "Todos os dias": every weekday.
  void setDaily() => _update(
    (s) => s.copyWith(
      draft: s.draft.copyWith(mode: ScheduleMode.daily, weekdays: _allDays),
    ),
  );

  /// "Dias específicos", keeping the current selection.
  void setSpecific() => _update(
    (s) => s.copyWith(draft: s.draft.copyWith(mode: ScheduleMode.specific)),
  );

  /// Turns [isoWeekday] on or off. In daily mode this switches to specific
  /// mode with every day but [isoWeekday].
  void toggleWeekday(int isoWeekday) => _update((s) {
    final current = s.draft.mode == ScheduleMode.daily
        ? _allDays
        : s.draft.weekdays;
    final weekdays = current.contains(isoWeekday)
        ? ({...current}..remove(isoWeekday))
        : {...current, isoWeekday};
    return s.copyWith(
      draft: s.draft.copyWith(mode: ScheduleMode.specific, weekdays: weekdays),
    );
  });

  /// Turns the reminder on or off. The time is kept, so turning it on again
  /// restores it (08:00 the first time).
  // Matches `Switch.onChanged`, so the form can pass it as a tear-off.
  // ignore: avoid_positional_boolean_parameters
  void setReminderOn(bool on) =>
      _update((s) => s.copyWith(draft: s.draft.copyWith(reminderOn: on)));

  void setReminderTime(LocalTime time) =>
      _update((s) => s.copyWith(draft: s.draft.copyWith(reminderTime: time)));

  /// Creates the habit (starting today) or updates it. Throws a
  /// [StateError] if the form cannot be saved.
  Future<void> save() async {
    final current = state.value;
    if (current == null || !current.canSave) {
      throw StateError('The habit form is not valid');
    }
    final draft = current.draft;
    final repository = ref.read(habitRepositoryProvider);
    final name = HabitName.normalize(draft.name);
    final id = habitId;
    if (id == null) {
      await repository.create(
        name: name,
        icon: draft.icon,
        schedule: draft.toSchedule(),
        startDate: ref.read(clockProvider).today(),
        reminderTime: draft.toReminder(),
      );
    } else {
      await repository.update(
        id,
        name: name,
        icon: draft.icon,
        schedule: draft.toSchedule(),
        reminderTime: draft.toReminder(),
      );
    }
    if (ref.mounted) _update((s) => s.copyWith(initial: s.draft));
  }

  void _update(HabitEditorState Function(HabitEditorState) change) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(change(current));
  }
}
