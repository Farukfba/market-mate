import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';
import 'package:market_mate/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Authentication Flow Integration Tests', () {
    testWidgets('complete sign up and sign in flow', (tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Wait for app to initialize
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Should land on login screen
      expect(find.text('Welcome Back!'), findsOneWidget);

      // Navigate to Sign Up
      final signUpButton = find.text('Sign Up');
      await tester.tap(signUpButton);
      await tester.pumpAndSettle();

      // Fill in sign up form
      final nameField = find.byType(TextFormField).at(0);
      await tester.enterText(nameField, 'Integration Test User');
      await tester.pumpAndSettle();

      final emailField = find.byType(TextFormField).at(1);
      await tester.enterText(emailField, 'integration.test@example.com');
      await tester.pumpAndSettle();

      final phoneField = find.byType(TextFormField).at(2);
      await tester.enterText(phoneField, '1234567890');
      await tester.pumpAndSettle();

      final passwordField = find.byType(TextFormField).at(3);
      await tester.enterText(passwordField, 'password123');
      await tester.pumpAndSettle();

      final confirmPasswordField = find.byType(TextFormField).at(4);
      await tester.enterText(confirmPasswordField, 'password123');
      await tester.pumpAndSettle();

      // Select Customer role
      final customerCard = find.text('Customer');
      await tester.tap(customerCard);
      await tester.pumpAndSettle();

      // Submit sign up
      final createAccountButton = find.widgetWithText(ElevatedButton, 'Create Account');
      await tester.tap(createAccountButton);
      
      // Wait for authentication and navigation
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Should navigate to customer home after successful signup
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('sign out flow', (tester) async {
      // Assuming user is logged in from previous test
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to profile
      final profileIcon = find.byIcon(Icons.person);
      await tester.tap(profileIcon);
      await tester.pumpAndSettle();

      // Tap sign out
      final signOutButton = find.text('Sign Out');
      await tester.tap(signOutButton);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Should return to login screen
      expect(find.text('Welcome Back!'), findsOneWidget);
    });
  });

  group('Customer Request Flow Integration Tests', () {
    testWidgets('create and track delivery request', (tester) async {
      // Start app and sign in
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // If on login screen, sign in
      if (find.text('Welcome Back!').evaluate().isNotEmpty) {
        final emailField = find.byType(TextFormField).at(0);
        await tester.enterText(emailField, 'customer@test.com');
        
        final passwordField = find.byType(TextFormField).at(1);
        await tester.enterText(passwordField, 'password123');
        
        final signInButton = find.widgetWithText(ElevatedButton, 'Sign In');
        await tester.tap(signInButton);
        await tester.pumpAndSettle(const Duration(seconds: 3));
      }

      // Create new request
      final createRequestButton = find.text('Create Request');
      await tester.tap(createRequestButton);
      await tester.pumpAndSettle();

      // Fill in request details
      final itemDescriptionField = find.byType(TextFormField).first;
      await tester.enterText(itemDescriptionField, 'Test delivery item');
      await tester.pumpAndSettle();

      // Submit request
      final submitButton = find.widgetWithText(ElevatedButton, 'Submit Request');
      await tester.tap(submitButton);
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify request was created
      expect(find.text('Test delivery item'), findsOneWidget);
    });
  });

  group('Error Handling Integration Tests', () {
    testWidgets('handles network errors gracefully', (tester) async {
      // Start app
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Try to sign in with invalid credentials
      final emailField = find.byType(TextFormField).at(0);
      await tester.enterText(emailField, 'invalid@test.com');
      
      final passwordField = find.byType(TextFormField).at(1);
      await tester.enterText(passwordField, 'wrongpassword');
      
      final signInButton = find.widgetWithText(ElevatedButton, 'Sign In');
      await tester.tap(signInButton);
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Should show error message
      expect(find.textContaining('error', findRichText: true, skipOffstage: false), findsAtLeastNWidgets(1));
    });
  });
}
