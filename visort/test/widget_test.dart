import 'package:flutter_test/flutter_test.dart';
import 'package:visort/main.dart';

void main() {
  testWidgets('Visort brand smoke test', (WidgetTester tester) async {
    // Build VisortApp and trigger a frame.
    await tester.pumpWidget(const VisortApp());

    // Verify that our brand header is displayed.
    expect(find.text('Visort'), findsOneWidget);
  });
}
