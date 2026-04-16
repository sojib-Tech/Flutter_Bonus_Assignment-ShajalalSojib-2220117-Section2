import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_class/main.dart';

void main() {
  testWidgets('app builds', (WidgetTester tester) async {
	await tester.pumpWidget(const FlutterUIApp());
	expect(find.text('Tasks'), findsOneWidget);
  });
}

