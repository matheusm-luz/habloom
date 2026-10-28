import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_header.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  testWidgets('"Seu progresso" sits above the "Métricas" header', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpLocalized(tester, const MetricsHeader());
    expect(
      tester.getTopLeft(find.text('Seu progresso')).dy,
      lessThan(tester.getTopLeft(find.text('Métricas')).dy),
    );
    expect(
      tester.getSemantics(find.text('Métricas')),
      matchesSemantics(label: 'Métricas', isHeader: true),
    );
    handle.dispose();
  });
}
