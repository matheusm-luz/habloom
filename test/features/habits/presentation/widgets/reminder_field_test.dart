import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/presentation/widgets/reminder_field.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  const hint =
      'As notificações estão desativadas. Sem elas, o lembrete não aparece.';

  late List<bool> switched;
  late List<LocalTime> times;
  late int requests;
  late int settings;

  setUp(() {
    switched = [];
    times = [];
    requests = 0;
    settings = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    bool on = true,
    LocalTime time = LocalTime.defaultReminder,
    NotificationAccess? access = NotificationAccess.granted,
  }) => pumpLocalized(
    tester,
    SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: ReminderField(
        on: on,
        time: time,
        access: access,
        onChanged: switched.add,
        onTimeChanged: times.add,
        onRequest: () => requests += 1,
        onOpenSettings: () => settings += 1,
      ),
    ),
  );

  testWidgets('off: switch off, "Sem lembrete", no time field', (tester) async {
    await pump(tester, on: false);
    expect(find.text('Lembrete'), findsOneWidget);
    expect(find.text('Sem lembrete'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(find.text('08:00'), findsNothing);

    await tester.tap(find.byType(Switch));
    expect(switched, [true]);
  });

  testWidgets('on: the time field shows 08:00 and the helper', (tester) async {
    await pump(tester);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('Nos dias programados do hábito.'), findsOneWidget);
  });

  testWidgets('the time field opens the time picker', (tester) async {
    await pump(tester);
    await tester.tap(find.text('08:00'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);

    // Switch to text input and type 07:30.
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), '07');
    await tester.enterText(fields.at(1), '30');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(times, [const LocalTime(7, 30)]);
  });

  testWidgets('denied: hint with "Permitir"', (tester) async {
    await pump(tester, access: NotificationAccess.denied);
    expect(find.text(hint), findsOneWidget);
    expect(find.byIcon(LucideIcons.bellOff), findsOneWidget);
    final text = tester.widget<Text>(find.text(hint));
    expect(text.style?.color, AppColors.alertText);
    final box = tester.widget<DecoratedBox>(
      find
          .ancestor(of: find.text(hint), matching: find.byType(DecoratedBox))
          .first,
    );
    expect((box.decoration as BoxDecoration).color, AppColors.alertBackground);

    await tester.tap(find.text('Permitir'));
    expect(requests, 1);
    expect(settings, 0);
  });

  testWidgets('blocked: hint with "Abrir configurações"', (tester) async {
    await pump(tester, access: NotificationAccess.blocked);
    expect(find.text(hint), findsOneWidget);
    expect(find.text('Permitir'), findsNothing);

    await tester.tap(find.text('Abrir configurações'));
    expect(settings, 1);
    expect(requests, 0);
  });

  for (final (description, on, access) in [
    ('granted', true, NotificationAccess.granted),
    ('still loading', true, null),
    ('switch off', false, NotificationAccess.denied),
  ]) {
    testWidgets('$description: no hint', (tester) async {
      await pump(tester, on: on, access: access);
      expect(find.text(hint), findsNothing);
    });
  }

  testWidgets('semantics and touch targets (AC21)', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, access: NotificationAccess.denied);

    expect(
      tester.getSemantics(find.byType(Switch)),
      matchesSemantics(
        label: 'Ativar lembrete',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(find.bySemanticsLabel('Horário do lembrete, 08:00'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
