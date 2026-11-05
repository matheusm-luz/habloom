import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/widgets/flame_icon.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';
import 'package:habloom/features/habits/presentation/widgets/onboarding_illustrations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  /// Whether [finder]'s subtree adds any semantics node of its own.
  void expectNoSemantics(WidgetTester tester, Finder finder) {
    final node = tester.getSemantics(finder);
    expect(node.label, isEmpty);
    expect(node.childrenCount, 0);
  }

  testWidgets('garden row: soil, sprout, leaves, flower', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpLocalized(tester, const OnboardingGardenIllustration());
    expect([
      for (final tile in tester.widgetList<GardenTile>(find.byType(GardenTile)))
        tile.level,
    ], GardenLevel.values);
    expectNoSemantics(tester, find.byType(OnboardingGardenIllustration));
    semantics.dispose();
  });

  testWidgets('streak: flame and shield', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpLocalized(tester, const OnboardingStreakIllustration());
    expect(find.byType(FlameIcon), findsOneWidget);
    expect(find.byIcon(LucideIcons.shield), findsOneWidget);
    expectNoSemantics(tester, find.byType(OnboardingStreakIllustration));
    semantics.dispose();
  });

  testWidgets('notifications: bell', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpLocalized(tester, const OnboardingBellIllustration());
    expect(find.byIcon(LucideIcons.bell), findsOneWidget);
    expectNoSemantics(tester, find.byType(OnboardingBellIllustration));
    semantics.dispose();
  });
}
