import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/task/task_bloc.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/models/task_model.dart';
import '../../data/service_locator.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'task_details_screen.dart';

class AgentTasksScreen extends StatelessWidget {
  final String agentId;

  const AgentTasksScreen({
    Key? key,
    required this.agentId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    print('🔵 [AgentTasksScreen] Building screen for agent: $agentId');
    return BlocProvider(
      create: (context) {
        print('🔵 [AgentTasksScreen] Creating TaskBloc');
        final bloc = TaskBloc(
          taskRepository: ServiceLocator().taskRepository,
        );
        print('🔵 [AgentTasksScreen] Dispatching TaskLoadAgentTasks');
        bloc.add(TaskLoadAgentTasks(agentId));
        return bloc;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Tasks'),
        ),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            print('🔷 [AgentTasksScreen] TaskBloc state: ${state.runtimeType}');
            if (state is TaskLoading) {
              print('⏳ [AgentTasksScreen] Loading tasks...');
              return const Center(child: CircularProgressIndicator());
            } else if (state is TaskListLoaded) {
              print('🟢 [AgentTasksScreen] Loaded ${state.tasks.length} tasks');
              if (state.tasks.isEmpty) {
                print('⚠️ [AgentTasksScreen] Task list is empty');
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.task_outlined,
                        size: 80,
                        color: AppColors.textSecondary.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No tasks yet',
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Assigned tasks will appear here',
                        style: AppTextStyles.body1.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Separate tasks by status
              print('🔵 [AgentTasksScreen] Separating tasks by status');
              final activeTasks = state.tasks
                  .where((t) =>
                      t.status == 'assigned' || t.status == 'in_progress')
                  .toList();

              final completedTasks =
                  state.tasks.where((t) => t.status == 'completed').toList();

              print('  📋 Active tasks: ${activeTasks.length}');
              print('  ✅ Completed tasks: ${completedTasks.length}');

              return DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    TabBar(
                      tabs: [
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Active'),
                              if (activeTasks.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${activeTasks.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Tab(text: 'Completed (${completedTasks.length})'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          // Active Tasks
                          activeTasks.isEmpty
                              ? Center(
                                  child: Text(
                                    'No active tasks',
                                    style: AppTextStyles.body1.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: activeTasks.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    return _TaskCard(task: activeTasks[index]);
                                  },
                                ),

                          // Completed Tasks
                          completedTasks.isEmpty
                              ? Center(
                                  child: Text(
                                    'No completed tasks',
                                    style: AppTextStyles.body1.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: completedTasks.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    return _TaskCard(
                                        task: completedTasks[index]);
                                  },
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            } else if (state is TaskError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading tasks',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.message,
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;

  const _TaskCard({required this.task});

  Color _getStatusColor() {
    switch (task.status) {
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

  IconData _getStatusIcon() {
    switch (task.status) {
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

  String _getStatusText() {
    switch (task.status) {
      case 'assigned':
        return 'New Task';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      default:
        return task.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BlocProvider<TaskBloc>(
                create: (context) => TaskBloc(
                  taskRepository: ServiceLocator().taskRepository,
                ),
                child: TaskDetailsScreen(task: task),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getStatusIcon(),
                          size: 16,
                          color: _getStatusColor(),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _getStatusText(),
                          style: AppTextStyles.caption.copyWith(
                            color: _getStatusColor(),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    timeago.format(
                      DateTime.fromMillisecondsSinceEpoch(task.createdAt),
                    ),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Task Description
              Text(
                'Delivery Task',
                style: AppTextStyles.body1.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              // Customer Info
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Request ID: ${task.requestId.substring(0, 8)}...',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Earnings
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Earnings',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '₦${task.earnings.toStringAsFixed(2)}',
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),

              if (task.status == 'assigned') ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<TaskBloc>().add(
                            TaskMarkInProgress(task.taskId),
                          );
                    },
                    child: const Text('Start Task'),
                  ),
                ),
              ],

              if (task.status == 'in_progress') ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<TaskBloc>().add(
                            TaskComplete(task.taskId),
                          );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                    ),
                    child: const Text('Complete Task'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
