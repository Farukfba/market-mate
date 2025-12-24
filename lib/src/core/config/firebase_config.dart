import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'env_config.dart';

/// Firebase configuration for MarketMate
/// 
/// This class initializes Firebase for Android platform only.
class FirebaseConfig {
  static FirebaseOptions get androidOptions => const FirebaseOptions(
        apiKey: EnvConfig.firebaseWebApiKey,
        appId: EnvConfig.firebaseAppIdAndroid,
        messagingSenderId: EnvConfig.firebaseMessagingSenderId,
        projectId: EnvConfig.firebaseProjectId,
        databaseURL: EnvConfig.firebaseDatabaseUrl,
        storageBucket: '${EnvConfig.firebaseProjectId}.appspot.com',
      );

  /// Initialize Firebase with platform-specific options
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: androidOptions,
      );
      
      if (kDebugMode) {
        print('✅ Firebase initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Firebase initialization error: $e');
      }
      rethrow;
    }
  }

  /// Check if Firebase is already initialized
  static bool get isInitialized {
    try {
      Firebase.app();
      return true;
    } catch (e) {
      return false;
    }
  }
}
