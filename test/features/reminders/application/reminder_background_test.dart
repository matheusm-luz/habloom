import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/reminders/application/reminder_background.dart';
import 'package:habloom/features/reminders/data/reminder_payload.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';

import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late bool disposed;
  final today = LocalDate(2026, 11, 3);

  setUp(() {
    db = createTestDatabase();
    disposed = false;
  });
  tearDown(() => db.close());

  ProviderContainer createContainer() => ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWith((ref) {
        ref.onDispose(() => disposed = true);
        return FixedClock(DateTime(2026, 11, 3, 9));
      }),
      ...fakeReminderOverrides(),
    ],
  );

  NotificationResponse response(String? actionId, String habitId) =>
      NotificationResponse(
        notificationResponseType:
            NotificationResponseType.selectedNotificationAction,
        actionId: actionId,
        payload: ReminderPayloadCodec.encode(
          ReminderPayload(habitId: habitId, date: today, fingerprint: 'f'),
          zone: 'UTC',
        ),
      );

  test('"Marcar como feito" records the check-in and disposes', () async {
    final habit = await seedHabit(db, name: 'Ler');
    await handleBackgroundResponse(
      response('mark_done', habit.id),
      createContainer,
    );

    final row = (await db.select(db.checkIns).get()).single;
    expect((row.habitId, row.date), (habit.id, today));
    expect(disposed, isTrue);
  });

  test('another response opens no container and writes nothing', () async {
    final habit = await seedHabit(db, name: 'Ler');
    await handleBackgroundResponse(response(null, habit.id), () {
      fail('No container expected');
    });
    expect(await db.select(db.checkIns).get(), isEmpty);
  });
}
