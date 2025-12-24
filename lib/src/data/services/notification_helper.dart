import '../models/request_model.dart';
import 'firebase_realtime_service.dart';

/// Helper class for sending push notifications
class NotificationHelper {
  final FirebaseRealtimeService _realtimeService;

  NotificationHelper({required FirebaseRealtimeService realtimeService})
      : _realtimeService = realtimeService;

  /// Send notification when a new message is received
  Future<void> sendNewMessageNotification({
    required String recipientUserId,
    required String senderName,
    required String messageText,
    required String requestId,
  }) async {
    try {
      final user = await _realtimeService.getUser(recipientUserId);
      if (user?.fcmToken == null) {
        print('🔴 No FCM token for user: $recipientUserId');
        return;
      }

      final notification = {
        'title': 'New message from $senderName',
        'body': messageText,
      };

      final data = {
        'type': 'message',
        'requestId': requestId,
        'senderId': senderName,
      };

      print('📤 Sending message notification to: $recipientUserId');
      print('📤 Notification: $notification');
      print('📤 Data: $data');
    } catch (e) {
      print('🔴 Error sending message notification: $e');
    }
  }

  /// Send notification when request is assigned to agent
  Future<void> sendRequestAssignedNotification({
    required String agentId,
    required RequestModel request,
  }) async {
    try {
      final user = await _realtimeService.getUser(agentId);
      if (user?.fcmToken == null) {
        print('🔴 No FCM token for agent: $agentId');
        return;
      }

      final notification = {
        'title': 'New Delivery Request',
        'body':
            'You have a new delivery request: ${request.itemDescription.isNotEmpty ? request.itemDescription : "Package delivery"}',
      };

      final data = {
        'type': 'task_assignment',
        'requestId': request.requestId,
        'estimatedFee': request.estimatedFee.toString(),
      };

      print('📤 Sending assignment notification to agent: $agentId');
      print('📤 Notification: $notification');
      print('📤 Data: $data');
    } catch (e) {
      print('🔴 Error sending assignment notification: $e');
    }
  }

  /// Send notification when task status changes
  Future<void> sendTaskStatusUpdateNotification({
    required String customerId,
    required String status,
    required String requestId,
  }) async {
    try {
      final user = await _realtimeService.getUser(customerId);
      if (user?.fcmToken == null) {
        print('🔴 No FCM token for customer: $customerId');
        return;
      }

      String title;
      String body;

      switch (status) {
        case 'in_progress':
          title = 'Delivery In Progress';
          body = 'Your delivery agent has started the delivery';
          break;
        case 'completed':
          title = 'Delivery Completed';
          body = 'Your delivery has been completed successfully';
          break;
        default:
          title = 'Delivery Update';
          body = 'Your delivery status has been updated';
      }

      final notification = {
        'title': title,
        'body': body,
      };

      final data = {
        'type': 'task_update',
        'requestId': requestId,
        'status': status,
      };

      print('📤 Sending status update notification to customer: $customerId');
      print('📤 Notification: $notification');
      print('📤 Data: $data');
    } catch (e) {
      print('🔴 Error sending status update notification: $e');
    }
  }

  /// Send notification when delivery is completed
  Future<void> sendDeliveryCompletedNotification({
    required String customerId,
    required String requestId,
  }) async {
    try {
      final user = await _realtimeService.getUser(customerId);
      if (user?.fcmToken == null) {
        print('🔴 No FCM token for customer: $customerId');
        return;
      }

      final notification = {
        'title': 'Delivery Completed!',
        'body':
            'Your delivery has been completed. Please rate your experience.',
      };

      final data = {
        'type': 'delivery_completed',
        'requestId': requestId,
      };

      print(
          '📤 Sending delivery completed notification to customer: $customerId');
      print('📤 Notification: $notification');
      print('📤 Data: $data');
    } catch (e) {
      print('🔴 Error sending delivery completed notification: $e');
    }
  }

  /// Send notification when agent receives a rating
  Future<void> sendRatingReceivedNotification({
    required String agentId,
    required double rating,
    required String? comment,
  }) async {
    try {
      final user = await _realtimeService.getUser(agentId);
      if (user?.fcmToken == null) {
        print('🔴 No FCM token for agent: $agentId');
        return;
      }

      final notification = {
        'title': 'New Rating Received',
        'body': comment != null && comment.isNotEmpty
            ? '$rating ⭐ - $comment'
            : 'You received a $rating star rating',
      };

      final data = {
        'type': 'rating_received',
        'rating': rating.toString(),
      };

      print('📤 Sending rating notification to agent: $agentId');
      print('📤 Notification: $notification');
      print('📤 Data: $data');
    } catch (e) {
      print('🔴 Error sending rating notification: $e');
    }
  }
}
