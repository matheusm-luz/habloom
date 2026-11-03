import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/reminders/data/reminder_payload.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_reconciliation.dart';

void main() {
  final payload = ReminderPayload(
    habitId: 'h1',
    date: LocalDate(2026, 11, 4),
    fingerprint: '0a1b2c3d',
  );

  const zone = 'America/Sao_Paulo';
  final encoded = ReminderPayloadCodec.encode(payload, zone: zone);

  test('encodes habit id, ISO date, fingerprint and zone as JSON', () {
    expect(jsonDecode(encoded), {
      'habitId': 'h1',
      'date': '2026-11-04',
      'fingerprint': '0a1b2c3d',
      'zone': zone,
    });
  });

  test('decode round-trips', () {
    expect(ReminderPayloadCodec.decode(encoded), payload);
    expect(ReminderPayloadCodec.decode(encoded, currentZone: zone), payload);
  });

  test('with a current zone, another zone decodes to null', () {
    expect(
      ReminderPayloadCodec.decode(encoded, currentZone: 'Europe/Lisbon'),
      isNull,
    );
  });

  test('with a current zone, a payload without zone decodes to null', () {
    const noZone = '{"habitId":"h1","date":"2026-11-04","fingerprint":"a"}';
    expect(ReminderPayloadCodec.decode(noZone), isNotNull);
    expect(ReminderPayloadCodec.decode(noZone, currentZone: zone), isNull);
  });

  for (final (description, input) in [
    ('null', null),
    ('empty', ''),
    ('not JSON', 'habit h1'),
    ('a JSON list', '["h1"]'),
    ('a missing key', '{"habitId":"h1","date":"2026-11-04"}'),
    (
      'a non-string value',
      '{"habitId":1,"date":"2026-11-04","fingerprint":"a"}',
    ),
    ('a bad date', '{"habitId":"h1","date":"2026-02-30","fingerprint":"a"}'),
  ]) {
    test('decodes $description to null', () {
      expect(ReminderPayloadCodec.decode(input), isNull);
    });
  }

  test('toRef keeps the id and decodes the payload', () {
    expect(
      ReminderPayloadCodec.toRef(7, encoded),
      ScheduledReminderRef(id: 7, payload: payload),
    );
    expect(
      ReminderPayloadCodec.toRef(7, encoded, currentZone: 'Europe/Lisbon'),
      const ScheduledReminderRef(id: 7, payload: null),
    );
    expect(
      ReminderPayloadCodec.toRef(8, 'garbage'),
      const ScheduledReminderRef(id: 8, payload: null),
    );
  });
}
