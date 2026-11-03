import 'dart:async';

import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/features/checkins/application/check_in_repository_provider.dart';
import 'package:habloom/features/checkins/domain/check_in_window.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/reminders/application/reminder_sync.dart';
import 'package:habloom/features/reminders/data/local_notifications_scheduler.dart';
import 'package:habloom/features/reminders/data/reminder_payload.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_actions.g.dart';

/// What happens when the user acts on a reminder notification.
@Riverpod(keepAlive: true)
class ReminderActions extends _$ReminderActions {
  final StreamController<void> _openToday = StreamController.broadcast();

  @override
  void build() => ref.onDispose(_openToday.close);

  /// Emits when a notification body was tapped: the app goes to Today.
  Stream<void> get openTodayRequests => _openToday.stream;

  /// Handles a tap on a notification: "Marcar como feito" ([actionId]
  /// `mark_done`) records the check-in; a tap on the body (no action id)
  /// asks for Today (AC13).
  Future<void> handleResponse({
    required String? actionId,
    required String? payload,
  }) async {
    if (actionId == LocalNotificationsScheduler.markDoneActionId) {
      await markDone(payload);
    } else if (actionId == null || actionId.isEmpty) {
      _openToday.add(null);
    }
  }

  /// Records a check-in for the notification's habit on its date, then
  /// reconciles. Returns whether a check-in was written.
  ///
  /// Nothing is written when [payload] is malformed, the habit is deleted or
  /// archived, the date is outside [CheckInWindow], or the habit is already
  /// checked on that date (AC8). The plugin dismisses the notification
  /// either way.
  Future<bool> markDone(String? payload) async {
    final reminder = ReminderPayloadCodec.decode(payload);
    if (reminder == null) return false;

    final habit = await ref
        .read(habitRepositoryProvider)
        .getById(reminder.habitId);
    final today = ref.read(clockProvider).today();
    var changed = false;
    if (habit != null &&
        CheckInWindow.canEdit(
          habit: habit,
          date: reminder.date,
          today: today,
        )) {
      changed = await ref
          .read(checkInRepositoryProvider)
          .markDone(habit.id, reminder.date);
    }
    if (ref.mounted) await ref.read(reminderSyncProvider.notifier).resync();
    return changed;
  }
}
