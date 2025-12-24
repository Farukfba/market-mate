import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:io' show Platform;

/// Top-level background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handle background messages here
  print('Handling background message: ${message.messageId}');
}

/// Service for Firebase Cloud Messaging
class FcmService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // ==================== INITIALIZATION ====================

  /// Initializes FCM service
  Future<void> initialize() async {
    // Request notification permissions
    await _requestPermission();

    // Configure foreground notification presentation
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Set background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification taps
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Check for initial message (app opened from terminated state)
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  /// Requests notification permission
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    print('FCM Permission status: ${settings.authorizationStatus}');
  }



  // ==================== TOKEN MANAGEMENT ====================

  /// Gets FCM token
  Future<String?> getToken() async {
    return await _messaging.getToken();
  }

  /// Listens to token refresh
  Stream<String> onTokenRefresh() {
    return _messaging.onTokenRefresh;
  }

  /// Deletes FCM token
  Future<void> deleteToken() async {
    await _messaging.deleteToken();
  }

  // ==================== TOPIC SUBSCRIPTION ====================

  /// Subscribes to a topic
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
  }

  /// Unsubscribes from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
  }

  // ==================== MESSAGE HANDLING ====================

  /// Handles foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print('Foreground message received: ${message.messageId}');
    // Notification will be shown automatically by FCM
  }

  /// Handles notification tap
  void _handleNotificationTap(RemoteMessage message) {
    print('Notification tapped: ${message.messageId}');
    print('Data: ${message.data}');

    // Handle navigation based on notification data
    _handleNotificationNavigation(message.data);
  }



  /// Handles navigation based on notification data
  void _handleNotificationNavigation(Map<String, dynamic> data) {
    // Extract navigation info from data
    final type = data['type'] as String?;
    final id = data['id'] as String?;

    if (type == null || id == null) return;

    // Navigate based on type
    switch (type) {
      case 'new_request':
        // Navigate to request details
        print('Navigate to request: $id');
        break;
      case 'task_update':
        // Navigate to task details
        print('Navigate to task: $id');
        break;
      case 'new_message':
        // Navigate to chat
        print('Navigate to chat: $id');
        break;
      case 'agent_verified':
        // Navigate to agent home
        print('Navigate to agent home');
        break;
      default:
        print('Unknown notification type: $type');
    }
  }

  // ==================== NOTIFICATION METHODS ====================

  /// Shows a local notification (for testing)
  Future<void> showNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    // Note: Local notifications removed - using FCM only
    print('Notification: $title - $body');
  }

  /// Cancels all notifications
  Future<void> cancelAllNotifications() async {
    // Note: Local notifications removed - using FCM only
  }

  /// Cancels a specific notification
  Future<void> cancelNotification(int id) async {
    // Note: Local notifications removed - using FCM only
  }

  // ==================== BADGE MANAGEMENT ====================

  /// Sets app badge count (iOS only)
  Future<void> setBadgeCount(int count) async {
    if (Platform.isIOS) {
      await _messaging.setAutoInitEnabled(true);
      // iOS badge management would be handled here
    }
  }
}
