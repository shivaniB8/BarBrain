import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:alcohol_mixer/main.dart';
import 'package:alcohol_mixer/providers/bar_brain_provider.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => BarBrainProvider(),
        child: const BarBrainApp(),
      ),
    );
    expect(find.text('BarBrain'), findsOneWidget);
  });
}
