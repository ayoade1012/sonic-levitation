import 'package:flutter_test/flutter_test.dart';

import 'package:sonic_levitation/main.dart';

void main() {
  testWidgets('Simulator renders core controls', (WidgetTester tester) async {
    await tester.pumpWidget(const SonicLevitationApp());
    await tester.pump();

    expect(find.text('Sonic Levitation'), findsOneWidget);
    expect(find.text('Object preset'), findsOneWidget);
    expect(find.text('Hardware export'), findsOneWidget);
  });
}
