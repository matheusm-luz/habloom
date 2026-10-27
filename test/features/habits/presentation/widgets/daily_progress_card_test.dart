import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/widgets/progress_ring.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/presentation/widgets/daily_progress_card.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, int done, int total) =>
      pumpLocalized(
        tester,
        DailyProgressCard(
          progress: DailyProgress(done: done, total: total),
        ),
      );

  testWidgets('2/5: "Você está quase lá", 3 left', (tester) async {
    await pumpCard(tester, 2, 5);
    expect(find.text('2/5'), findsOneWidget);
    expect(find.text('Você está quase lá'), findsOneWidget);
    expect(find.text('Faltam 3 hábitos para completar o dia.'), findsOneWidget);
    final ring = tester.widget<ProgressRing>(find.byType(ProgressRing));
    expect(ring.value, 0.4);
  });

  testWidgets('0/5: "Um novo dia para crescer"', (tester) async {
    await pumpCard(tester, 0, 5);
    expect(find.text('0/5'), findsOneWidget);
    expect(find.text('Um novo dia para crescer'), findsOneWidget);
    expect(find.text('Faltam 5 hábitos para completar o dia.'), findsOneWidget);
  });

  testWidgets('4/5: "Falta 1 hábito"', (tester) async {
    await pumpCard(tester, 4, 5);
    expect(find.text('Falta 1 hábito para completar o dia.'), findsOneWidget);
  });

  testWidgets('5/5: day complete', (tester) async {
    await pumpCard(tester, 5, 5);
    expect(
      find.text('Dia completo! Você ficou 1% melhor hoje.'),
      findsOneWidget,
    );
    expect(
      find.text('Cada dia completo faz seu jardim crescer.'),
      findsOneWidget,
    );
  });

  testWidgets('announces "Progresso do dia: 2 de 5 hábitos feitos"', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpCard(tester, 2, 5);
    expect(
      find.bySemanticsLabel('Progresso do dia: 2 de 5 hábitos feitos'),
      findsOneWidget,
    );
    // The ring number is not read on its own.
    expect(find.bySemanticsLabel('2/5'), findsNothing);
    handle.dispose();
  });
}
