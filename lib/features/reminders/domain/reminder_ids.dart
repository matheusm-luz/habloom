import 'dart:convert';

import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';

/// A 32-bit hash of a string.
typedef StringHash = int Function(String input);

/// A planned reminder with the notification id it is scheduled under.
typedef IdentifiedReminder = ({int id, PlannedReminder reminder});

/// FNV-1a 32-bit hash of [input]'s UTF-8 bytes. Stable across runs and
/// platforms, unlike `String.hashCode`.
int fnv1a32(String input) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(input)) {
    hash = ((hash ^ byte) * 0x01000193) & 0xffffffff;
  }
  return hash;
}

const _idMask = 0x7fffffff;

/// The natural notification id of a reminder for [habitId] on [date]: the
/// FNV-1a hash of `habitId|yyyy-MM-dd`, masked to 31 bits so it fits the
/// Android notification id (a non-negative Java `int`).
int reminderId(String habitId, LocalDate date, {StringHash hash = fnv1a32}) =>
    hash('$habitId|${date.toIsoString()}') & _idMask;

/// Gives each reminder in [plan] a distinct id, avoiding [reserved].
///
/// Each reminder takes its natural [reminderId]; on a clash with an id
/// already taken it probes the next ids (linear probing, wrapping at 2^31).
/// Reminders earlier in [plan] keep their natural id first.
List<IdentifiedReminder> assignIds(
  Iterable<PlannedReminder> plan, {
  Set<int> reserved = const {},
  StringHash hash = fnv1a32,
}) {
  final taken = {...reserved};
  return [
    for (final reminder in plan)
      (
        id: _claim(
          taken,
          reminderId(reminder.habitId, reminder.date, hash: hash),
        ),
        reminder: reminder,
      ),
  ];
}

int _claim(Set<int> taken, int natural) {
  var id = natural;
  while (!taken.add(id)) {
    id = (id + 1) & _idMask;
  }
  return id;
}
