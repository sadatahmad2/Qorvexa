import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brandsip/screens/onboarding_screen.dart';

void main() {
  testWidgets('Smoke test', (WidgetTester tester) async {
    // Build OnboardingScreen and trigger a frame.
    await tester.pumpWidget(const MaterialApp(
      home: OnboardingScreen(),
    ));

    // Let the introductory micro-animations complete and settle
    await tester.pumpAndSettle();

    // Verify that our app name is present.
    expect(find.text('QORVEXA'), findsOneWidget);

    // Verify that "Get Started" button is present.
    expect(find.text('Get Started'), findsOneWidget);
  });
}
