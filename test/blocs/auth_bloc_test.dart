import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:market_mate/src/blocs/auth/auth_bloc.dart';
import 'package:market_mate/src/blocs/auth/auth_event.dart';
import 'package:market_mate/src/data/repositories/auth_repository.dart';
import 'package:market_mate/src/data/models/user_model.dart';

// Mock classes
class MockAuthRepository extends Mock implements AuthRepository {}

// Fake classes
class FakeUserModel extends Fake implements UserModel {}

void main() {
  late MockAuthRepository mockAuthRepository;

  setUpAll(() {
    // Register fallback values
    registerFallbackValue(FakeUserModel());
  });

  setUp(() {
    mockAuthRepository = MockAuthRepository();
  });

  group('AuthBloc Tests', () {
    const testEmail = 'test@example.com';
    const testPassword = 'password123';
    const testName = 'Test User';
    const testPhone = '1234567890';
    const testRole = 'customer';
    
    final testUser = UserModel(
      userId: 'user123',
      email: testEmail,
      name: testName,
      phone: testPhone,
      role: testRole,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    test('AuthBloc can be instantiated with mock repository', () async {
      // Create a stream controller for this test
      final authStreamController = StreamController<User?>();
      
      when(() => mockAuthRepository.authStateChanges)
          .thenAnswer((_) => authStreamController.stream);
      
      final authBloc = AuthBloc(authRepository: mockAuthRepository);
      expect(authBloc, isNotNull);
      expect(authBloc, isA<AuthBloc>());
      
      // Close bloc first, which cancels its subscription
      await authBloc.close();
      
      // Now we can safely close the stream
      await authStreamController.close();
    });

    test('Mock repository is ready', () {
      expect(mockAuthRepository, isNotNull);
      expect(mockAuthRepository, isA<AuthRepository>());
    });

    test('UserModel can be created for testing', () {
      expect(testUser, isNotNull);
      expect(testUser.userId, 'user123');
      expect(testUser.email, testEmail);
    });
  });
}
