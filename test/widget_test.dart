// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:platter_jose/main.dart';

void main() {
  testWidgets('Chess app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ChessApp());

    // Verify that the chess game title appears
    expect(find.text('♔ Chess Game'), findsOneWidget);

    // Verify that the turn indicator appears
    expect(find.textContaining('Current Turn'), findsOneWidget);

    // Verify that New Game button exists
    expect(find.text('New Game'), findsOneWidget);
  });
}
