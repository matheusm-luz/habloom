import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/backup/presentation/widgets/backup_info_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows a stroke icon, a header title, the body and children', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      const BackupInfoCard(
        icon: LucideIcons.cloud,
        title: 'Backup automático',
        body: 'O Android pode guardar uma cópia.',
        children: [Text('child')],
      ),
    );

    final icon = tester.widget<Icon>(find.byIcon(LucideIcons.cloud));
    final context = tester.element(find.byType(BackupInfoCard));
    expect(icon.color, context.habloomColors.primary);
    expect(find.text('Backup automático'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Backup automático')),
      matchesSemantics(label: 'Backup automático', isHeader: true),
    );
    expect(find.text('O Android pode guardar uma cópia.'), findsOneWidget);
    expect(find.text('child'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
    handle.dispose();
  });

  testWidgets('without children it shows only the header and body', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const BackupInfoCard(
        icon: LucideIcons.fileText,
        title: 'Backup manual',
        body: 'Salve tudo.',
      ),
    );

    expect(find.byIcon(LucideIcons.fileText), findsOneWidget);
    expect(find.text('Backup manual'), findsOneWidget);
    expect(find.text('Salve tudo.'), findsOneWidget);
  });
}
