import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void setupFirebaseCoreMocks() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mock Firebase Core
  const MethodChannel firebaseCoreChannel = MethodChannel(
    'plugins.flutter.io/firebase_core',
  );

  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(firebaseCoreChannel, (MethodCall call) async {
    switch (call.method) {
      case 'Firebase#initializeCore':
        return [
          {
            'name': '[DEFAULT]',
            'options': {
              'apiKey': 'test-api-key',
              'appId': 'test-app-id',
              'messagingSenderId': 'test-sender-id',
              'projectId': 'test-project-id',
            },
            'pluginConstants': const <String, String>{},
          }
        ];
      case 'Firebase#initializeApp':
        return {
          'name': call.arguments['appName'],
          'options': call.arguments['options'],
          'pluginConstants': const <String, String>{},
        };
      default:
        return null;
    }
  });

  // Mock Firebase Auth
  const MethodChannel firebaseAuthChannel = MethodChannel(
    'plugins.flutter.io/firebase_auth',
  );

  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(firebaseAuthChannel, (MethodCall call) async {
    switch (call.method) {
      case 'Auth#registerIdTokenListener':
      case 'Auth#registerStateListener':
        return {};
      default:
        return null;
    }
  });
}
