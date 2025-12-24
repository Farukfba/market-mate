import 'package:equatable/equatable.dart';

/// Task model representing agent assignments
class TaskModel extends Equatable {
  final String taskId;
  final String requestId;
  final String agentId;
  final String customerId;
  final String status; // 'assigned', 'accepted', 'en_route', 'arrived', 'in_progress', 'completed', 'cancelled'
  final int createdAt;
  final int? acceptedAt;
  final int? startedAt;
  final int? completedAt;
  final double earnings;

  const TaskModel({
    required this.taskId,
    required this.requestId,
    required this.agentId,
    required this.customerId,
    required this.status,
    required this.createdAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    required this.earnings,
  });

  /// Creates a TaskModel from JSON
  factory TaskModel.fromJson(Map<String, dynamic> json, String taskId) {
    return TaskModel(
      taskId: taskId,
      requestId: json['requestId'] as String,
      agentId: json['agentId'] as String,
      customerId: json['customerId'] as String,
      status: json['status'] as String,
      createdAt: json['createdAt'] as int,
      acceptedAt: json['acceptedAt'] as int?,
      startedAt: json['startedAt'] as int?,
      completedAt: json['completedAt'] as int?,
      earnings: (json['earnings'] ?? 0.0).toDouble(),
    );
  }

  /// Converts TaskModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'requestId': requestId,
      'agentId': agentId,
      'customerId': customerId,
      'status': status,
      'createdAt': createdAt,
      if (acceptedAt != null) 'acceptedAt': acceptedAt,
      if (startedAt != null) 'startedAt': startedAt,
      if (completedAt != null) 'completedAt': completedAt,
      'earnings': earnings,
    };
  }

  /// Creates a copy of this TaskModel with optional new values
  TaskModel copyWith({
    String? taskId,
    String? requestId,
    String? agentId,
    String? customerId,
    String? status,
    int? acceptedAt,
    int? startedAt,
    int? completedAt,
    double? earnings,
  }) {
    return TaskModel(
      taskId: taskId ?? this.taskId,
      requestId: requestId ?? this.requestId,
      agentId: agentId ?? this.agentId,
      customerId: customerId ?? this.customerId,
      status: status ?? this.status,
      createdAt: createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      earnings: earnings ?? this.earnings,
    );
  }

  /// Checks if task is assigned (newly created)
  bool get isAssigned => status == 'assigned';

  /// Checks if task is accepted by agent
  bool get isAccepted => status == 'accepted';

  /// Checks if agent is en route
  bool get isEnRoute => status == 'en_route';

  /// Checks if agent has arrived
  bool get isArrived => status == 'arrived';

  /// Checks if task is in progress
  bool get isInProgress => status == 'in_progress';

  /// Checks if task is completed
  bool get isCompleted => status == 'completed';

  /// Checks if task is cancelled
  bool get isCancelled => status == 'cancelled';

  /// Checks if task is active (not completed or cancelled)
  bool get isActive => !isCompleted && !isCancelled;

  @override
  List<Object?> get props => [
        taskId,
        requestId,
        agentId,
        customerId,
        status,
        createdAt,
        acceptedAt,
        startedAt,
        completedAt,
        earnings,
      ];

  @override
  String toString() {
    return 'TaskModel(taskId: $taskId, requestId: $requestId, agentId: $agentId, status: $status)';
  }
}
