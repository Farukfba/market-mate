import 'package:flutter_bloc/flutter_bloc.dart';
import 'task_event.dart';
import '../../data/repositories/task_repository.dart';

export 'task_event.dart';

/// Task BLoC
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _taskRepository;

  TaskBloc({
    required TaskRepository taskRepository,
  })  : _taskRepository = taskRepository,
        super(const TaskInitial()) {
    on<TaskCreate>(_onCreate);
    on<TaskLoad>(_onLoad);
    on<TaskLoadAgentTasks>(_onLoadAgentTasks);
    on<TaskLoadCustomerTasks>(_onLoadCustomerTasks);
    on<TaskAccept>(_onAccept);
    on<TaskMarkEnRoute>(_onMarkEnRoute);
    on<TaskMarkArrived>(_onMarkArrived);
    on<TaskMarkInProgress>(_onMarkInProgress);
    on<TaskComplete>(_onComplete);
    on<TaskUpdateEarnings>(_onUpdateEarnings);
  }

  /// Creates a new task
  Future<void> _onCreate(TaskCreate event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    try {
      final taskId = await _taskRepository.createTask(
        requestId: event.requestId,
        agentId: event.agentId,
        customerId: event.customerId,
        estimatedEarnings: event.estimatedEarnings,
      );

      emit(TaskCreated(taskId));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  /// Loads a task
  Future<void> _onLoad(TaskLoad event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    try {
      final task = await _taskRepository.getTask(event.taskId);
      if (task != null) {
        emit(TaskLoaded(task));
      } else {
        emit(const TaskError('Task not found'));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  /// Loads agent's tasks
  Future<void> _onLoadAgentTasks(
      TaskLoadAgentTasks event, Emitter<TaskState> emit) async {
    print('🔵 [TaskBloc] Loading tasks for agent: ${event.agentId}');
    emit(const TaskLoading());
    try {
      await emit.forEach(
        _taskRepository.streamAgentTasks(event.agentId),
        onData: (tasks) {
          print('🟢 [TaskBloc] Received ${tasks.length} tasks');
          for (var task in tasks) {
            print(
                '  - Task ${task.taskId}: ${task.status} - Earnings: ₦${task.earnings}');
          }
          return TaskListLoaded(tasks);
        },
        onError: (error, stackTrace) {
          print('🔴 [TaskBloc] Error loading tasks: $error');
          return TaskError(error.toString());
        },
      );
    } catch (e) {
      print('🔴 [TaskBloc] Exception loading tasks: $e');
      emit(TaskError(e.toString()));
    }
  }

  /// Loads customer's tasks
  Future<void> _onLoadCustomerTasks(
      TaskLoadCustomerTasks event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    try {
      await emit.forEach(
        _taskRepository.streamCustomerTasks(event.customerId),
        onData: (tasks) => TaskListLoaded(tasks),
        onError: (error, stackTrace) => TaskError(error.toString()),
      );
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  /// Accepts task
  Future<void> _onAccept(TaskAccept event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    try {
      await _taskRepository.acceptTask(event.taskId);
      emit(const TaskAccepted());
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  /// Marks task as en route
  Future<void> _onMarkEnRoute(
      TaskMarkEnRoute event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    try {
      await _taskRepository.markEnRoute(event.taskId);
      emit(const TaskStatusUpdated('en_route'));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  /// Marks task as arrived
  Future<void> _onMarkArrived(
      TaskMarkArrived event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    try {
      await _taskRepository.markArrived(event.taskId);
      emit(const TaskStatusUpdated('arrived'));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  /// Marks task as in progress
  Future<void> _onMarkInProgress(
      TaskMarkInProgress event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    try {
      await _taskRepository.markInProgress(event.taskId);
      emit(const TaskStatusUpdated('in_progress'));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  /// Completes task
  Future<void> _onComplete(TaskComplete event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    try {
      await _taskRepository.completeTask(event.taskId);
      emit(const TaskCompleted());
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  /// Updates task earnings
  Future<void> _onUpdateEarnings(
      TaskUpdateEarnings event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    try {
      await _taskRepository.updateEarnings(event.taskId, event.earnings);
      emit(const TaskEarningsUpdated());
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }
}
