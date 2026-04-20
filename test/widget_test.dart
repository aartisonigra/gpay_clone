import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gpay_clone/main.dart'; // Import your main.dart

void main() {
  testWidgets('GPayClone loads without errors', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GPayClone());

    // Check that GPayClone is loaded
    expect(find.byType(GPayClone), findsOneWidget);

    // Example: Check if FloatingActionButton exists
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
