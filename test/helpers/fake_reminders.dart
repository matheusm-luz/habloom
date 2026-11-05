import 'package:habloom/features/reminders/domain/notification_access.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_reconciliation.dart';
import 'package:habloom/features/reminders/domain/reminder_scheduler.dart';
import 'package:meta/meta.dart';

/// A call made on [FakeReminderScheduler].
@immutable
sealed class SchedulerCall {
  const new();
}

final class ScheduleCall extends SchedulerCall {
  const new(this.id, this.reminder);

  final int id;
  final PlannedReminder reminder;

  @override
  bool operator ==(Object other) =>
      other is ScheduleCall && other.id == id && other.reminder == reminder;

  @override
  int get hashCode => Object.hash(id, reminder);

  @override
  String toString() => 'schedule($id, $reminder)';
}

final class CancelCall extends SchedulerCall {
  const new(this.id);

  final int id;

  @override
  bool operator ==(Object other) => other is CancelCall && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'cancel($id)';
}

/// An in-memory [ReminderScheduler]: [pendingById] and [shownById] stand for
/// the OS state, [calls] logs every schedule and cancel.
final class FakeReminderScheduler implements ReminderScheduler {
  final Map<int, PlannedReminder> pendingById = {};
  final Map<int, PlannedReminder> shownById = {};
  final List<SchedulerCall> calls = [];

  /// The pending reminders, ordered by date, time and habit id.
  List<PlannedReminder> get pendingReminders =>
      pendingById.values.toList()..sort(_byDateTime);

  /// The calls that changed something: [ScheduleCall] and [CancelCall].
  Iterable<ScheduleCall> get scheduleCalls => calls.whereType<ScheduleCall>();
  Iterable<CancelCall> get cancelCalls => calls.whereType<CancelCall>();

  /// Moves the pending notification [id] to the tray, as the OS does at its
  /// time.
  void deliver(int id) {
    final reminder = pendingById.remove(id);
    if (reminder == null) throw StateError('No pending reminder $id');
    shownById[id] = reminder;
  }

  @override
  Future<List<ScheduledReminderRef>> pending() async => _refs(pendingById);

  @override
  Future<List<ScheduledReminderRef>> shown() async => _refs(shownById);

  @override
  Future<void> schedule(PlannedReminder reminder, int id) async {
    calls.add(ScheduleCall(id, reminder));
    shownById.remove(id);
    pendingById[id] = reminder;
  }

  @override
  Future<void> cancel(int id) async {
    calls.add(CancelCall(id));
    pendingById.remove(id);
    shownById.remove(id);
  }

  static List<ScheduledReminderRef> _refs(Map<int, PlannedReminder> byId) => [
    for (final MapEntry(key: id, value: reminder) in byId.entries)
      ScheduledReminderRef(id: id, payload: reminder.payload),
  ];

  static int _byDateTime(PlannedReminder a, PlannedReminder b) {
    final byDate = a.date.compareTo(b.date);
    if (byDate != 0) return byDate;
    final byTime = a.time.compareTo(b.time);
    if (byTime != 0) return byTime;
    return a.habitId.compareTo(b.habitId);
  }
}

/// A [NotificationAccessGateway] with a settable [state]. [request] counts
/// the calls and moves [state] to [requestResult] when one is set.
final class FakeNotificationAccessGateway implements NotificationAccessGateway {
  new({
    this.state = NotificationAccess.granted,
    this.requestResult,
    this.runtimePermission = true,
  });

  NotificationAccess state;

  /// What the next [request] calls leave [state] at; `null` keeps it.
  NotificationAccess? requestResult;

  /// When set, [request] counts the call and throws it.
  Exception? requestError;

  /// What [hasRuntimePermission] returns (Android 13+ by default).
  bool runtimePermission;

  int requestCount = 0;
  int openSettingsCount = 0;

  @override
  Future<NotificationAccess> current() async => state;

  @override
  Future<NotificationAccess> request() async {
    requestCount += 1;
    if (requestError case final error?) throw error;
    return state = requestResult ?? state;
  }

  @override
  Future<bool> hasRuntimePermission() async => runtimePermission;

  @override
  Future<void> openSettings() async => openSettingsCount += 1;
}
