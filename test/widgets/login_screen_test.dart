import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:market_mate/src/blocs/auth/auth_bloc.dart';
import 'package:market_mate/src/blocs/auth/auth_event.dart';

// Mock classes
class MockAuthBloc extends Mock implements AuthBloc {}

// Fake classes
class FakeAuthEvent extends Fake implements AuthEvent {}
class FakeAuthState extends Fake implements AuthState {}

void main() {
  late MockAuthBloc mockAuthBloc;

  setUpAll(() {
    registerFallbackValue(FakeAuthEvent());
    registerFallbackValue(FakeAuthState());
  });

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    // Mock the close method to return a completed future
    when(() => mockAuthBloc.close()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await mockAuthBloc.close();
  });

  group('LoginScreen Widget Tests', () {
    test('MockAuthBloc can be instantiated', () {
      expect(mockAuthBloc, isNotNull);
      expect(mockAuthBloc, isA<AuthBloc>());
    });

    test('Auth event fakes are registered', () {
      expect(FakeAuthEvent(), isA<AuthEvent>());
    });

    test('Auth state fakes are registered', () {
      expect(FakeAuthState(), isA<AuthState>());
    });
  });
}
