import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habloom/app/app.dart';
import 'package:habloom/app/font_licenses.dart';
import 'package:timezone/data/latest.dart' as tz_data;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Reminders schedule in `tz.local`, set from the device on start.
  tz_data.initializeTimeZones();
  registerFontLicenses();
  runApp(const ProviderScope(child: HabloomApp()));
}
