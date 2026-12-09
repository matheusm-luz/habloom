import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/backup/presentation/backup_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../helpers/fake_backup_files.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeBackupFiles files;

  setUp(() => files = FakeBackupFiles());

  /// Opens the app at [width] dp with [textScale], then the backup screen
  /// from the Today header.
  Future<void> open(
    WidgetTester tester, {
    required double width,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpHabloomApp(tester, backupFiles: files);
    await tester.tap(find.bySemanticsLabel('Configurações'));
    await settle(tester);
    await tester.tap(find.text('Backup e dados'));
    await settle(tester);
    expect(find.byType(BackupScreen), findsOneWidget);
  }

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );

  bool enabled(WidgetTester tester, String label) =>
      tester.widget<ButtonStyleButton>(button(label)).onPressed != null;

  testWidgets('the Today header icon is labelled "Configurações"', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpHabloomApp(tester);

    final icon = find.ancestor(
      of: find.byIcon(LucideIcons.settings),
      matching: find.byType(IconButton),
    );
    expect(
      tester.getSemantics(icon),
      matchesSemantics(
        label: 'Configurações',
        tooltip: 'Configurações',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  for (final width in [412.0, 360.0]) {
    testWidgets('at $width dp: labels, tap targets and contrast', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, width: width);

      expect(find.bySemanticsLabel('Exportar dados'), findsOneWidget);
      expect(find.bySemanticsLabel('Importar dados'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      expect(tester.getSize(button('Importar dados')).height, greaterThan(47));
      handle.dispose();
    });
  }

  testWidgets('no overflow at 360 dp with text scale 1.3', (tester) async {
    await open(tester, width: 360, textScale: 1.3);
    // Long content scrolls; nothing overflows.
    await tester.scrollUntilVisible(button('Importar dados'), 100);

    expect(tester.takeException(), isNull);
    expect(find.text('Importar dados'), findsOneWidget);
  });

  for (final (action, progress) in [
    ('Exportar dados', 'Exportando dados'),
    ('Importar dados', 'Importando dados'),
  ]) {
    testWidgets('during "$action" both buttons are disabled and show '
        'progress', (tester) async {
      final handle = tester.ensureSemantics();
      final gate = Completer<void>();
      files.gate = gate;
      await open(tester, width: 412);

      await tester.tap(button(action));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();

      expect(find.bySemanticsLabel(progress), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final other = action == 'Exportar dados'
          ? 'Importar dados'
          : 'Exportar dados';
      expect(enabled(tester, progress), isFalse);
      expect(enabled(tester, other), isFalse);
      // A second tap does nothing.
      await tester.tap(button(other), warnIfMissed: false);
      await tester.pump();
      expect(files.saveCalls + files.pickCalls, 1);

      gate.complete();
      await settle(tester);
      await settle(tester);
      expect(enabled(tester, 'Exportar dados'), isTrue);
      expect(enabled(tester, 'Importar dados'), isTrue);
      handle.dispose();
    });
  }
}
