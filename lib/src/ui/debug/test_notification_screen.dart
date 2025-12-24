import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';

/// Debug screen to test local notifications
class TestNotificationScreen extends StatefulWidget {
  const TestNotificationScreen({Key? key}) : super(key: key);

  @override
  State<TestNotificationScreen> createState() => _TestNotificationScreenState();
}

class _TestNotificationScreenState extends State<TestNotificationScreen> {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  String _status = '';

  Future<void> _sendTestNotification(String type) async {
    setState(() => _status = 'Sending $type notification...');

    try {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'messages',
        'Messages',
        channelDescription: 'Chat message notifications',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
      );

      const NotificationDetails notificationDetails =
          NotificationDetails(android: androidDetails);

      String title = '';
      String body = '';

      switch (type) {
        case 'message':
          title = 'New message from John Doe';
          body = 'Hey! I need help with my delivery';
          break;
        case 'assignment':
          title = 'New Delivery Request';
          body = 'You have a new delivery request: Package delivery';
          break;
        case 'in_progress':
          title = 'Delivery In Progress';
          body = 'Your delivery is now in progress';
          break;
        case 'completed':
          title = 'Delivery Completed';
          body = 'Your delivery has been completed successfully';
          break;
        case 'rating_prompt':
          title = 'Delivery Completed';
          body = 'Please rate your delivery experience';
          break;
        case 'rating_received':
          title = 'New Rating Received';
          body = 'You received a 5-star rating! Great work!';
          break;
      }

      await _notificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch % 100000,
        title,
        body,
        notificationDetails,
      );

      setState(() => _status = '✅ $type notification sent successfully!');
    } catch (e) {
      setState(() => _status = '❌ Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final currentRole =
        authState is AuthAuthenticated ? authState.user.role : 'unknown';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Notifications'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info Card
            Card(
              color: AppColors.primary.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text('Test Notifications',
                            style: AppTextStyles.headingMedium),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Current role: ${currentRole.toUpperCase()}\n\n'
                      'Tap any button below to trigger a test notification. '
                      'These are LOCAL notifications that will appear on this device.',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Status
            if (_status.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _status.startsWith('✅')
                      ? AppColors.success.withOpacity(0.1)
                      : _status.startsWith('❌')
                          ? AppColors.error.withOpacity(0.1)
                          : AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _status.startsWith('✅')
                        ? AppColors.success
                        : _status.startsWith('❌')
                            ? AppColors.error
                            : AppColors.warning,
                  ),
                ),
                child: Text(
                  _status,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: _status.startsWith('✅')
                        ? AppColors.success
                        : _status.startsWith('❌')
                            ? AppColors.error
                            : AppColors.warning,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Chat Notifications
            Text('💬 Chat Notifications',
                style: AppTextStyles.headingMedium
                    .copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _sendTestNotification('message'),
              icon: const Icon(Icons.message),
              label: const Text('Test Message Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),

            // Task Notifications
            Text('📋 Task Notifications',
                style: AppTextStyles.headingMedium
                    .copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _sendTestNotification('assignment'),
              icon: const Icon(Icons.assignment),
              label: const Text('Test Assignment Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warning,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _sendTestNotification('in_progress'),
              icon: const Icon(Icons.pending_actions),
              label: const Text('Test In Progress Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.info,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _sendTestNotification('completed'),
              icon: const Icon(Icons.check_circle),
              label: const Text('Test Completed Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),

            // Rating Notifications
            Text('⭐ Rating Notifications',
                style: AppTextStyles.headingMedium
                    .copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _sendTestNotification('rating_prompt'),
              icon: const Icon(Icons.rate_review),
              label: const Text('Test Rating Prompt'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _sendTestNotification('rating_received'),
              icon: const Icon(Icons.star),
              label: const Text('Test Rating Received'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),

            // Info about real notifications
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline,
                            color: Colors.blue.shade700, size: 20),
                        const SizedBox(width: 8),
                        Text('How Real Notifications Work',
                            style: AppTextStyles.headingSmall
                                .copyWith(color: Colors.blue.shade700)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• When you send a chat message, the recipient gets a notification\n'
                      '• When a request is assigned, the agent is notified\n'
                      '• Status changes notify the customer\n'
                      '• Completed deliveries prompt for ratings\n'
                      '• Rating submissions notify the agent\n\n'
                      'All these are currently logging to console. To see them on another device, '
                      'you would need to implement FCM server-side message sending.',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: Colors.blue.shade900),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
