import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/task/task_bloc.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/models/task_model.dart';
import '../../data/service_locator.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../chat/chat_screen.dart';

class TaskDetailsScreen extends StatelessWidget {
  final TaskModel task;

  const TaskDetailsScreen({
    Key? key,
    required this.task,
  }) : super(key: key);

  Color _getStatusColor(String status) {
    switch (status) {
      case 'assigned':
        return AppColors.info;
      case 'in_progress':
        return AppColors.primary;
      case 'completed':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'assigned':
        return Icons.assignment;
      case 'in_progress':
        return Icons.local_shipping;
      case 'completed':
        return Icons.check_circle;
      default:
        return Icons.info;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'assigned':
        return 'New Task';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final currentUserId =
        authState is AuthAuthenticated ? authState.user.userId : '';

    return BlocProvider(
      create: (context) => TaskBloc(
        taskRepository: ServiceLocator().taskRepository,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Task Details'),
          actions: [
            if (task.status == 'in_progress')
              IconButton(
                icon: const Icon(Icons.chat),
                onPressed: () async {
                  // Get request details for chat
                  final requestSnapshot = await ServiceLocator()
                      .realtimeService
                      .database
                      .ref('requests/${task.requestId}')
                      .get();

                  if (requestSnapshot.exists && context.mounted) {
                    // Convert Firebase data properly
                    dynamic _convertToMap(dynamic value) {
                      if (value is Map) {
                        return value.map((key, val) =>
                            MapEntry(key.toString(), _convertToMap(val)));
                      } else if (value is List) {
                        return value
                            .map((item) => _convertToMap(item))
                            .toList();
                      }
                      // Return primitive types as-is
                      return value;
                    }

                    final requestData = _convertToMap(requestSnapshot.value)
                        as Map<String, dynamic>;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          request: ServiceLocator().requestRepository.fromMap(
                                task.requestId,
                                requestData,
                              ),
                          currentUserId: currentUserId,
                          currentUserRole: 'agent',
                        ),
                      ),
                    );
                  }
                },
                tooltip: 'Chat with Customer',
              ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _getStatusColor(task.status),
                      _getStatusColor(task.status).withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _getStatusIcon(task.status),
                          color: Colors.white,
                          size: 40,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getStatusText(task.status),
                                style: AppTextStyles.h2.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                timeago.format(
                                  DateTime.fromMillisecondsSinceEpoch(
                                    task.createdAt,
                                  ),
                                ),
                                style: AppTextStyles.body2.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Earnings Card
                    Card(
                      color: AppColors.success.withOpacity(0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet,
                              color: AppColors.success,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Earnings',
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₦${task.earnings.toStringAsFixed(2)}',
                                    style: AppTextStyles.h2.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Task Information
                    Text('Task Information', style: AppTextStyles.h3),
                    const SizedBox(height: 12),

                    _InfoTile(
                      icon: Icons.receipt,
                      label: 'Request ID',
                      value: task.requestId.substring(0, 12) + '...',
                    ),
                    const SizedBox(height: 8),
                    _InfoTile(
                      icon: Icons.person,
                      label: 'Customer ID',
                      value: task.customerId.substring(0, 12) + '...',
                    ),

                    if (task.acceptedAt != null) ...[
                      const SizedBox(height: 8),
                      _InfoTile(
                        icon: Icons.check_circle_outline,
                        label: 'Accepted',
                        value: timeago.format(
                          DateTime.fromMillisecondsSinceEpoch(
                            task.acceptedAt!,
                          ),
                        ),
                      ),
                    ],

                    if (task.completedAt != null) ...[
                      const SizedBox(height: 8),
                      _InfoTile(
                        icon: Icons.done_all,
                        label: 'Completed',
                        value: timeago.format(
                          DateTime.fromMillisecondsSinceEpoch(
                            task.completedAt!,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Action Buttons
                    if (task.status == 'assigned')
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.read<TaskBloc>().add(
                                  TaskMarkInProgress(task.taskId),
                                );
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Start Task'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),

                    if (task.status == 'in_progress') ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.read<TaskBloc>().add(
                                  TaskComplete(task.taskId),
                                );
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.check_circle),
                          label: const Text('Complete Task'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                    ],

                    if (task.status == 'completed') ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.success.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Task Completed Successfully',
                                style: AppTextStyles.body1.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTextStyles.body2.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
