/// Environment configuration for MarketMate
/// 
/// This file should be created manually and never committed to version control.
/// Create a .env file in the project root with the following structure:
///
/// GOOGLE_MAPS_API_KEY=your_maps_api_key_here
/// FIREBASE_PROJECT_ID=your_firebase_project_id
/// FIREBASE_WEB_API_KEY=your_firebase_web_api_key
/// FIREBASE_MESSAGING_SENDER_ID=your_sender_id
/// FIREBASE_APP_ID_ANDROID=your_android_app_id

class EnvConfig {
  // TODO: Replace these with your actual Firebase configuration values
  // Get these from Firebase Console → Project Settings
  
  static const String firebaseProjectId = 'marketmate-bd1f0';
  static const String firebaseWebApiKey = 'AIzaSyBlDsJTUtwySk2I9QZdL34nfspecIPiWUs';
  static const String firebaseDatabaseUrl = 'https://marketmate-bd1f0-default-rtdb.firebaseio.com/';
  static const String firebaseMessagingSenderId = '988060007284';
  static const String firebaseAppIdAndroid = '1:988060007284:android:955ec46d45fde37daf4a21';
  
  // Google Maps API Key (Android)
  static const String googleMapsApiKeyAndroid = 'AIzaSyB_lRTT7OJl8xQCyd3SACYJ63MCFkl1iEQ';
  
  // App Configuration
  static const String appName = 'MarketMate';
  static const String packageName = 'com.example.market_mate';
  
  // Feature Flags
  static const bool enableCrashlytics = false;
  static const bool enableAnalytics = false;
  
  // API Endpoints (for future use)
  static const String baseUrl = 'https://us-central1-$firebaseProjectId.cloudfunctions.net';
}
