// The path works in every app, whatever its name in pubspec.yaml is.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/feed_module/core/ui.dart';

void main() {
  testWidgets('- and + change the number of days', (tester) async {
    var days = 5;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => StepperRow(
            text: '$days',
            onLess: () => setState(() => days--),
            onMore: () => setState(() => days++),
          ),
        ),
      ),
    ));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('6'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(find.text('5'), findsOneWidget);
  });
}
