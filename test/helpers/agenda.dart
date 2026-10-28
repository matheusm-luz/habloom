import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';

import 'pump_app.dart';

/// Taps the Agenda tab and waits for it to settle.
Future<void> openAgenda(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Agenda'),
    ),
  );
  await settle(tester);
}

/// The Agenda's [GardenDayCell] for [date].
Finder findDayCell(LocalDate date) =>
    find.byWidgetPredicate((w) => w is GardenDayCell && w.day.date == date);
