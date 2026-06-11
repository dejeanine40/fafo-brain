// Widget tests for the shared FAFO UI components. These don't require
// Firebase, so they can run anywhere `flutter test` runs.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fafo/fafo_widgets.dart';

void main() {
  testWidgets('FafoSisterMessage shows its text', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: FafoSisterMessage(text: 'We got this, sis.'),
      ),
    ));

    expect(find.text('We got this, sis.'), findsOneWidget);
  });

  testWidgets('FafoActionBox lists every step', (WidgetTester tester) async {
    const steps = ['Find your contract.', 'Take photos.', 'Write a timeline.'];

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: FafoActionBox(steps: steps),
      ),
    ));

    expect(find.text('DO THIS NEXT'), findsOneWidget);
    for (final step in steps) {
      expect(find.text(step), findsOneWidget);
    }
  });
}
