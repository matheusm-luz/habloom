import 'dart:convert';

import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_reconciliation.dart';

/// Converts [ReminderPayload] to and from the notification payload string:
/// `{"habitId": …, "date": "yyyy-MM-dd", "fingerprint": …, "zone": …}`.
///
/// `zone` is the IANA time zone the notification was scheduled in. The OS
/// keeps a pending notification at the absolute instant of that zone, so one
/// from another zone must be rescheduled (AC12).
abstract final class ReminderPayloadCodec {
  static String encode(ReminderPayload payload, {required String zone}) =>
      jsonEncode({
        'habitId': payload.habitId,
        'date': payload.date.toIsoString(),
        'fingerprint': payload.fingerprint,
        'zone': zone,
      });

  /// The payload in [input], or `null` when it is missing or malformed (a
  /// notification the app does not recognise, which reconciliation cancels).
  ///
  /// With [currentZone], a payload scheduled in another zone (or with no
  /// zone) is also `null`, so it is cancelled and rescheduled.
  static ReminderPayload? decode(String? input, {String? currentZone}) {
    if (input == null || input.isEmpty) return null;
    final Object? json;
    try {
      json = jsonDecode(input);
    } on FormatException {
      return null;
    }
    if (json case {
      'habitId': final String habitId,
      'date': final String isoDate,
      'fingerprint': final String fingerprint,
    }) {
      final date = LocalDate.tryParse(isoDate);
      if (date == null) return null;
      if (currentZone != null && json['zone'] != currentZone) return null;
      return ReminderPayload(
        habitId: habitId,
        date: date,
        fingerprint: fingerprint,
      );
    }
    return null;
  }

  /// The [ScheduledReminderRef] of a notification with [id] and [payload],
  /// decoded as [decode] does.
  static ScheduledReminderRef toRef(
    int id,
    String? payload, {
    String? currentZone,
  }) => ScheduledReminderRef(
    id: id,
    payload: decode(payload, currentZone: currentZone),
  );
}
