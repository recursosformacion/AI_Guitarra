import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:virtuoso_tuner/main.dart';
import 'package:virtuoso_tuner/features/home/main_navigation_shell.dart';

void main() {
  testWidgets('Virtuoso Tuner App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: VirtuosoTunerApp(),
      ),
    );

    // Verify that the MainNavigationShell is mounted
    expect(find.byType(MainNavigationShell), findsOneWidget);
  });
}
