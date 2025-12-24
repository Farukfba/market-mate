import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/service_locator.dart';
import '../../data/models/request_model.dart';

/// Debug utility to assign pending requests to the current agent
class AssignRequestsToAgentScreen extends StatefulWidget {
  const AssignRequestsToAgentScreen({Key? key}) : super(key: key);

  @override
  State<AssignRequestsToAgentScreen> createState() =>
      _AssignRequestsToAgentScreenState();
}

class _AssignRequestsToAgentScreenState
    extends State<AssignRequestsToAgentScreen> {
  bool _isAssigning = false;
  String _status = '';
  List<String> _logs = [];

  Future<void> _assignPendingRequests() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      setState(() {
        _status = 'Error: Not authenticated';
      });
      return;
    }

    if (authState.user.role != 'agent') {
      setState(() {
        _status = 'Error: Only agents can use this feature';
      });
      return;
    }

    setState(() {
      _isAssigning = true;
      _status = 'Assigning requests...';
      _logs.clear();
    });

    try {
      final requestsRef =
          ServiceLocator().realtimeService.database.ref('requests');
      final tasksRef = ServiceLocator().realtimeService.database.ref('tasks');
      final snapshot = await requestsRef.get();

      if (!snapshot.exists) {
        setState(() {
          _status = 'No requests found';
          _isAssigning = false;
        });
        return;
      }

      final allData = Map<String, dynamic>.from(snapshot.value as Map);
      int assignedCount = 0;

      for (var entry in allData.entries) {
        final key = entry.key;
        final data = Map<String, dynamic>.from(entry.value as Map);
        final status = data['status'];

        if (status == 'pending') {
          // Assign this request to the agent
          await requestsRef.child(key).update({
            'assignedAgentId': authState.user.userId,
            'status': 'assigned',
            'updatedAt': DateTime.now().millisecondsSinceEpoch,
          });

          // Create a task for the agent
          final taskRef = tasksRef.push();
          await taskRef.set({
            'taskId': taskRef.key,
            'requestId': key,
            'agentId': authState.user.userId,
            'customerId': data['customerId'],
            'status': 'assigned',
            'earnings': data['estimatedFee'] ?? 500.0,
            'createdAt': DateTime.now().millisecondsSinceEpoch,
            'acceptedAt': null,
            'completedAt': null,
          });

          // Send notification to agent about new request assignment
          try {
            // Convert map to RequestModel for notification
            final requestData = Map<String, dynamic>.from(data);
            requestData['assignedAgentId'] = authState.user.userId;
            requestData['status'] = 'assigned';
            requestData['updatedAt'] = DateTime.now().millisecondsSinceEpoch;

            final request = RequestModel.fromJson(requestData, key);

            await ServiceLocator()
                .notificationHelper
                .sendRequestAssignedNotification(
                  agentId: authState.user.userId,
                  request: request,
                );
          } catch (e) {
            print('🟡 Failed to send assignment notification: $e');
            // Don't block assignment if notification fails
          }

          assignedCount++;
          setState(() {
            _logs.add(
                '✅ Assigned request $key (${data['itemDescription']}) to agent');
          });
        } else {
          setState(() {
            _logs.add('⏭️ Skipped request $key (status: $status)');
          });
        }
      }

      setState(() {
        _status = 'Done! Assigned $assignedCount requests';
        _isAssigning = false;
      });
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
        _isAssigning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assign Requests to Agent'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: AppColors.warning.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning, color: AppColors.warning),
                        const SizedBox(width: 8),
                        Text(
                          'Debug Tool',
                          style: AppTextStyles.h3.copyWith(
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This is a testing utility. In production, requests would be automatically assigned based on agent availability and location.',
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assign Pending Requests',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This will assign all pending requests to you and create tasks.',
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isAssigning ? null : _assignPendingRequests,
                      child: _isAssigning
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Assign Pending Requests to Me'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_status.isNotEmpty)
              Card(
                color: _status.startsWith('Error')
                    ? AppColors.error.withOpacity(0.1)
                    : AppColors.success.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _status,
                    style: AppTextStyles.body1.copyWith(
                      color: _status.startsWith('Error')
                          ? AppColors.error
                          : AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (_logs.isNotEmpty) ...[
              Text(
                'Log:',
                style: AppTextStyles.h3,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Card(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _logs.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          _logs[index],
                          style: AppTextStyles.caption,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
