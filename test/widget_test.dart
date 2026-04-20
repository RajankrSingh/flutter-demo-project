import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('smoke test renders app shell placeholder', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('TradeShift')),
        ),
      ),
    );

    expect(find.text('TradeShift'), findsOneWidget);
  });
}
