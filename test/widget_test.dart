import 'package:flutter_test/flutter_test.dart';
import 'package:autohome/main.dart';

void main() {
  testWidgets('AutoHome smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AutoHomeApp());
    expect(find.byType(AutoHomeApp), findsOneWidget);
  });
}
