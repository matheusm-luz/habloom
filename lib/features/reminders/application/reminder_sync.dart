import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/today_provider.dart';
import 'package:habloom/features/checkins/application/check_in_repository_provider.dart';
import 'package:habloom/features/checkins/application/check_ins_providers.dart';
import 'package:habloom/features/checkins/domain/completed_dates.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/reminders/application/reminder_providers.dart';
import 'package:habloom/features/reminders/domain/reminder_planner.dart';
import 'package:habloom/features/reminders/domain/reminder_reconciliation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_sync.g.dart';

/// Keeps the OS notifications equal to the planned reminders.
///
/// Reconciles after every change of the habits, the check-ins or the date,
/// which covers save, archive, restore, delete and check-ins from any
/// screen. On each app resume it first refreshes `tz.local`, so reminders
/// follow a time zone change (AC12). Kept alive while the app watches it.
@Riverpod(keepAlive: true)
class ReminderSync extends _$ReminderSync {
  Future<void>? _running;
  bool _again = false;

  @override
  void build() {
    void onChange(Object? _, Object? next) => unawaited(resync());
    ref
      ..listen(habitsProvider, onChange)
      ..listen(completedDatesProvider, onChange)
      ..listen(todayProvider, onChange);

    final lifecycle = AppLifecycleListener(onResume: _onResume);
    ref.onDispose(lifecycle.dispose);
  }

  Future<void> _onResume() async {
    try {
      await ref.read(timeZoneRefresherProvider)();
    } on Exception {
      // Keep the current zone; the reconcile still heals the rest.
    }
    // A write from the notification's background isolate may not reach this
    // isolate's streams (plan › Risks): read the check-ins again.
    ref.invalidate(checkInsProvider);
    await resync();
  }

  /// Plans the reminders, reads what the OS holds, and cancels and schedules
  /// the difference.
  ///
  /// Runs are serialised: a call during a run makes that run go once more
  /// with the latest inputs, and returns when it is done.
  Future<void> resync() {
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      try {
        await _reconcile();
      } on Exception {
        // A platform failure leaves the OS as it was; the next change,
        // resume or app start reconciles again.
      }
    } while (_again && ref.mounted);
  }

  Future<void> _reconcile() async {
    await ref.read(localTimeZoneProvider.future);
    // Straight from the database, not the providers: their `.future` may
    // lag behind a listener, and pause when nothing listens (the background
    // isolate).
    final habits = await ref.read(habitRepositoryProvider).getAll();
    final completed = completedDatesByHabit(
      await ref.read(checkInRepositoryProvider).watchAll().first,
    );
    if (!ref.mounted) return;
    final now = ref.read(clockProvider).now();
    final scheduler = ref.read(reminderSchedulerProvider);

    final desired = planReminders(
      habits: habits,
      completedDates: completed,
      now: now,
    );
    final diff = reconcileReminders(
      desired: desired,
      pending: await scheduler.pending(),
      shown: await scheduler.shown(),
      habits: habits,
      completedDates: completed,
    );
    for (final id in diff.toCancel) {
      await scheduler.cancel(id);
    }
    for (final (:id, :reminder) in diff.toSchedule) {
      await scheduler.schedule(reminder, id);
    }
  }
}
