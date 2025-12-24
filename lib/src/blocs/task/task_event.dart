import 'package:equatable/equatable.dart';
import '../../data/models/task_model.dart';

/// Task events
abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class TaskCreate extends TaskEvent {
  final String requestId;
  final String agentId;
  final String customerId;
  final double estimatedEarnings;

  const TaskCreate({
    required this.requestId,
    required this.agentId,
    required this.customerId,
    required this.estimatedEarnings,
  });

  @override
  List<Object?> get props => [requestId, agentId, customerId, estimatedEarnings];
}

class TaskLoad extends TaskEvent {
  final String taskId;

  const TaskLoad(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class TaskLoadAgentTasks extends TaskEvent {
  final String agentId;

  const TaskLoadAgentTasks(this.agentId);

  @override
  List<Object?> get props => [agentId];
}

class TaskLoadCustomerTasks extends TaskEvent {
  final String customerId;

  const TaskLoadCustomerTasks(this.customerId);

  @override
  List<Object?> get props => [customerId];
}

class TaskAccept extends TaskEvent {
  final String taskId;

  const TaskAccept(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class TaskMarkEnRoute extends TaskEvent {
  final String taskId;

  const TaskMarkEnRoute(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class TaskMarkArrived extends TaskEvent {
  final String taskId;

  const TaskMarkArrived(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class TaskMarkInProgress extends TaskEvent {
  final String taskId;

  const TaskMarkInProgress(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class TaskComplete extends TaskEvent {
  final String taskId;

  const TaskComplete(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class TaskUpdateEarnings extends TaskEvent {
  final String taskId;
  final double earnings;

  const TaskUpdateEarnings(this.taskId, this.earnings);

  @override
  List<Object?> get props => [taskId, earnings];
}

/// Task states
abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {
  const TaskInitial();
}

class TaskLoading extends TaskState {
  const TaskLoading();
}

class TaskCreated extends TaskState {
  final String taskId;

  const TaskCreated(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class TaskLoaded extends TaskState {
  final TaskModel task;

  const TaskLoaded(this.task);

  @override
  List<Object?> get props => [task];
}

class TaskListLoaded extends TaskState {
  final List<TaskModel> tasks;

  const TaskListLoaded(this.tasks);

  @override
  List<Object?> get props => [tasks];
}

class TaskAccepted extends TaskState {
  const TaskAccepted();
}

class TaskStatusUpdated extends TaskState {
  final String status;

  const TaskStatusUpdated(this.status);

  @override
  List<Object?> get props => [status];
}

class TaskCompleted extends TaskState {
  const TaskCompleted();
}

class TaskEarningsUpdated extends TaskState {
  const TaskEarningsUpdated();
}

class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  List<Object?> get props => [message];
}
