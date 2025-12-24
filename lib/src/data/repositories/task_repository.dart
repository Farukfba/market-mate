import '../services/firebase_realtime_service.dart';
import '../models/task_model.dart';

/// Repository for task operations
class TaskRepository {
  final FirebaseRealtimeService _realtimeService;

  TaskRepository({
    required FirebaseRealtimeService realtimeService,
  }) : _realtimeService = realtimeService;

  // ==================== TASK OPERATIONS ====================

  /// Creates a new task
  Future<String> createTask({
    required String requestId,
    required String agentId,
    required String customerId,
    required double estimatedEarnings,
  }) async {
    try {
      final task = TaskModel(
        taskId: '', // Will be set by service
        requestId: requestId,
        agentId: agentId,
        customerId: customerId,
        status: 'assigned',
        earnings: estimatedEarnings,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        acceptedAt: null,
        completedAt: null,
      );

      return await _realtimeService.createTask(task);
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  /// Gets a task by ID
  Future<TaskModel?> getTask(String taskId) async {
    try {
      return await _realtimeService.getTask(taskId);
    } catch (e) {
      throw Exception('Failed to get task: $e');
    }
  }

  /// Streams task data
  Stream<TaskModel?> streamTask(String taskId) {
    return _realtimeService.streamTask(taskId);
  }

  /// Streams agent's tasks
  Stream<List<TaskModel>> streamAgentTasks(String agentId) {
    print('🔵 [TaskRepository] Streaming tasks for agent: $agentId');
    return _realtimeService.streamAgentTasks(agentId);
  }

  /// Streams customer's tasks
  Stream<List<TaskModel>> streamCustomerTasks(String customerId) {
    return _realtimeService.streamCustomerTasks(customerId);
  }

  /// Agent accepts task
  Future<void> acceptTask(String taskId) async {
    try {
      await _realtimeService.updateTaskStatus(taskId, 'accepted');
    } catch (e) {
      throw Exception('Failed to accept task: $e');
    }
  }

  /// Agent marks as en route
  Future<void> markEnRoute(String taskId) async {
    try {
      await _realtimeService.updateTaskStatus(taskId, 'en_route');
    } catch (e) {
      throw Exception('Failed to mark en route: $e');
    }
  }

  /// Agent marks as arrived at pickup
  Future<void> markArrived(String taskId) async {
    try {
      await _realtimeService.updateTaskStatus(taskId, 'arrived');
    } catch (e) {
      throw Exception('Failed to mark arrived: $e');
    }
  }

  /// Agent marks as in progress
  Future<void> markInProgress(String taskId) async {
    try {
      await _realtimeService.updateTaskStatus(taskId, 'in_progress');
    } catch (e) {
      throw Exception('Failed to mark in progress: $e');
    }
  }

  /// Agent completes task
  Future<void> completeTask(String taskId) async {
    try {
      await _realtimeService.updateTaskStatus(taskId, 'completed');

      // Get task to update agent earnings
      final task = await _realtimeService.getTask(taskId);
      if (task != null) {
        await _realtimeService.addEarnings(task.agentId, task.earnings);
      }
    } catch (e) {
      throw Exception('Failed to complete task: $e');
    }
  }

  /// Updates task earnings
  Future<void> updateEarnings(String taskId, double earnings) async {
    try {
      await _realtimeService.updateTaskEarnings(taskId, earnings);
    } catch (e) {
      throw Exception('Failed to update earnings: $e');
    }
  }

  /// Gets active tasks count for agent
  Future<int> getActiveTasksCount(String agentId) async {
    try {
      return await _realtimeService.streamAgentTasks(agentId).first.then(
          (tasks) => tasks
              .where((t) =>
                  t.status == 'assigned' ||
                  t.status == 'accepted' ||
                  t.status == 'en_route' ||
                  t.status == 'arrived' ||
                  t.status == 'in_progress')
              .length);
    } catch (e) {
      return 0;
    }
  }

  /// Gets completed tasks count for agent
  Future<int> getCompletedTasksCount(String agentId) async {
    try {
      return await _realtimeService
          .streamAgentTasks(agentId)
          .first
          .then((tasks) => tasks.where((t) => t.status == 'completed').length);
    } catch (e) {
      return 0;
    }
  }

  /// Gets total earnings for agent
  Future<double> getTotalEarnings(String agentId) async {
    try {
      final tasks = await _realtimeService.streamAgentTasks(agentId).first;
      final completedTasks = tasks.where((t) => t.status == 'completed');
      return completedTasks.fold<double>(
          0.0, (sum, task) => sum + task.earnings);
    } catch (e) {
      return 0.0;
    }
  }
}
