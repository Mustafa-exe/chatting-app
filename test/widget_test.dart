import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chatflow/main.dart';

void main() {
  testWidgets('ChatFlow app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: ChatFlowApp()));

    // Verify that our app starts
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
