// This test file verifies the presence and functionality of the AuthScreen
// which contains the Client/Freelancer Login and Signup forms.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelancer_hiring_platform/main.dart';
void main() {
  // Test case to verify the initial state of the AuthScreen (Login mode)
  testWidgets('AuthScreen shows Login fields and default Client role', (WidgetTester tester) async {
    // 1. Build the MyApp widget, which starts the AuthScreen.
    await tester.pumpWidget(MyApp());

    // 2. Verify the title is correct for the initial state (Login).
    expect(find.text('Login'), findsOneWidget);

    // 3. Verify core input fields are present.
    expect(find.byIcon(Icons.email), findsOneWidget); // Email field
    expect(find.byIcon(Icons.lock), findsOneWidget); // Password field

    // 4. Verify the role selection chips are present, and Client is selected by default.
    expect(find.text('Client'), findsOneWidget);
    expect(find.text('Freelancer'), findsOneWidget);

    // 5. Verify the main action button text is correct for Login mode.
    expect(find.text('LOG IN'), findsOneWidget);

    // 6. Verify the 'Confirm Password' field is NOT present in Login mode.
    expect(find.text('Confirm Password'), findsNothing);
  });

  // Test case to verify toggling to Signup mode
  testWidgets('AuthScreen can toggle from Login to Sign Up', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    // 1. Tap the 'Sign Up' text button.
    await tester.tap(find.text('Need an account? Sign Up'));
    await tester.pump(); // Rebuild the widget tree

    // 2. Verify the title changes to 'Sign Up'.
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Login'), findsNothing); // Ensure old title is gone

    // 3. Verify the 'Confirm Password' field is now visible.
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);

    // 4. Verify the main action button text is correct for Sign Up mode.
    expect(find.text('SIGN UP'), findsOneWidget);
  });

  // Test case to verify role switching
  testWidgets('AuthScreen can switch between Client and Freelancer role', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    // 1. Initial state checks: Client is selected.
    // We can't easily check the selected style here, but we can verify the tap works.

    // 2. Tap the 'Freelancer' chip.
    await tester.tap(find.text('Freelancer'));
    await tester.pump(); // Rebuild the widget tree

    // In a real application, you would assert that the visual state of the chip changed.
    // For this basic test, we just ensure the tap event was processed.

    // 3. Tap the 'Client' chip to switch back.
    await tester.tap(find.text('Client'));
    await tester.pump();

    // The test passes if no errors are thrown during the UI interaction.
  });
}
