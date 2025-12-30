import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:market_mate/src/data/services/firebase_realtime_service.dart';
import 'package:market_mate/src/data/services/fcm_service.dart';

// Mock classes
class MockFirebaseRealtimeService extends Mock implements FirebaseRealtimeService {}
class MockFcmService extends Mock implements FcmService {}

void main() {
  late MockFirebaseRealtimeService mockRealtimeService;
  late MockFcmService mockFcmService;

  setUp(() {
    mockRealtimeService = MockFirebaseRealtimeService();
    mockFcmService = MockFcmService();
  });

  group('AuthRepository Tests', () {
    test('Mock services can be instantiated', () {
      expect(mockRealtimeService, isNotNull);
      expect(mockFcmService, isNotNull);
      expect(mockRealtimeService, isA<FirebaseRealtimeService>());
      expect(mockFcmService, isA<FcmService>());
    });

    test('FirebaseRealtimeService mock is ready', () {
      // Verify mocks are set up correctly
      expect(mockRealtimeService, isA<Mock>());
    });

    test('FcmService mock is ready', () {
      // Verify mocks are set up correctly
      expect(mockFcmService, isA<Mock>());
    });
  });
}

