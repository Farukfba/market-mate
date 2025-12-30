# Testing Guide

## Overview

MarketMate includes comprehensive test coverage across three levels:
- **Unit Tests**: Repository and BLoC logic testing
- **Widget Tests**: UI component testing
- **Integration Tests**: End-to-end user flow testing

## Running Tests

### Run All Tests
```bash
flutter test
```

### Run Specific Test Files
```bash
# Unit tests
flutter test test/repositories/auth_repository_test.dart
flutter test test/blocs/auth_bloc_test.dart

# Widget tests
flutter test test/widgets/login_screen_test.dart

# Integration tests (requires device/emulator)
flutter test integration_test/app_test.dart
```

### Run Tests with Coverage
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### Run Integration Tests on Device
```bash
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart
```

## Test Structure

```
test/
├── repositories/          # Repository unit tests
│   ├── auth_repository_test.dart
│   ├── request_repository_test.dart
│   └── ...
├── blocs/                 # BLoC unit tests
│   ├── auth_bloc_test.dart
│   ├── request_bloc_test.dart
│   └── ...
├── widgets/               # Widget tests
│   ├── login_screen_test.dart
│   ├── customer_home_test.dart
│   └── ...
└── helpers/               # Test utilities

integration_test/
└── app_test.dart          # E2E integration tests
```

## Writing Tests

### Unit Test Example (Repository)
```dart
test('signIn authenticates user successfully', () async {
  // Arrange
  when(() => mockFirebaseAuth.signInWithEmailAndPassword(
    email: testEmail,
    password: testPassword,
  )).thenAnswer((_) async => mockUserCredential);
  
  // Act
  final user = await authRepository.signIn(
    email: testEmail,
    password: testPassword,
  );
  
  // Assert
  expect(user.email, testEmail);
  verify(() => mockFirebaseAuth.signInWithEmailAndPassword(...)).called(1);
});
```

### BLoC Test Example
```dart
blocTest<AuthBloc, AuthState>(
  'emits [AuthLoading, AuthAuthenticated] when sign in succeeds',
  build: () => authBloc,
  act: (bloc) => bloc.add(AuthSignIn(email: 'test@test.com', password: 'pass')),
  expect: () => [
    AuthLoading(),
    AuthAuthenticated(user: testUser),
  ],
);
```

### Widget Test Example
```dart
testWidgets('renders login button', (tester) async {
  await tester.pumpWidget(createWidgetUnderTest());
  
  expect(find.text('Sign In'), findsOneWidget);
  expect(find.byType(ElevatedButton), findsOneWidget);
});
```

### Integration Test Example
```dart
testWidgets('complete authentication flow', (tester) async {
  app.main();
  await tester.pumpAndSettle();
  
  // Enter credentials
  await tester.enterText(find.byType(TextField).first, 'test@test.com');
  
  // Tap sign in
  await tester.tap(find.text('Sign In'));
  await tester.pumpAndSettle();
  
  // Verify navigation
  expect(find.text('Home'), findsOneWidget);
});
```

## Test Coverage Goals

- **Repositories**: 80%+ coverage
- **BLoCs**: 90%+ coverage
- **Widgets**: 70%+ coverage
- **Overall**: 75%+ coverage

## Mocking

We use `mocktail` for mocking in tests:

```dart
class MockAuthRepository extends Mock implements AuthRepository {}

// In test
when(() => mockRepo.method()).thenAnswer((_) async => result);
verify(() => mockRepo.method()).called(1);
```

## Continuous Integration

Tests run automatically on:
- Every commit (pre-commit hook)
- Pull requests
- Main branch pushes

## Troubleshooting

### "Bad state: No method stub was called from within `when()`"
- Ensure you're using `() =>` arrow function: `when(() => mock.method())`

### "MissingStubError"
- Register fallback values: `registerFallbackValue(FakeClass())`

### Integration tests timeout
- Increase timeout: `await tester.pumpAndSettle(const Duration(seconds: 10))`
- Check Firebase connectivity

### Widget test finds nothing
- Use `await tester.pumpAndSettle()` after interactions
- Check widget tree with `debugDumpApp()`

## Best Practices

1. **Arrange-Act-Assert**: Structure tests clearly
2. **One assertion per test**: Keep tests focused
3. **Descriptive test names**: Explain what's being tested
4. **Mock external dependencies**: Don't hit real Firebase in unit tests
5. **Test edge cases**: Not just happy paths
6. **Keep tests fast**: Unit tests should run in milliseconds
7. **Isolate tests**: Each test should be independent

## Running Tests in CI/CD

### GitHub Actions Example
```yaml
- name: Run tests
  run: flutter test --coverage
  
- name: Upload coverage
  uses: codecov/codecov-action@v2
  with:
    files: coverage/lcov.info
```

## Resources

- [Flutter Testing Documentation](https://docs.flutter.dev/testing)
- [bloc_test Package](https://pub.dev/packages/bloc_test)
- [mocktail Package](https://pub.dev/packages/mocktail)
- [Integration Testing](https://docs.flutter.dev/testing/integration-tests)
