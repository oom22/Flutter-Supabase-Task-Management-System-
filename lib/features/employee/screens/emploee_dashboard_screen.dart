import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/features/auth/bloc/auth_bloc.dart';
import 'package:task_manager_project/features/employee/screens/widgets/comment_bottom_sheet.dart';
import 'package:task_manager_project/features/employee/screens/widgets/status_filters_bar.dart';
import 'package:task_manager_project/features/employee/screens/widgets/task_card.dart';
import 'package:task_manager_project/features/task/bloc/task_bloc.dart';

class EmployeeDashboardScreen extends StatelessWidget {
  const EmployeeDashboardScreen({super.key});


  Color getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.red;
      case 'in_progress':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'No date';
    final now = DateTime.now();
    final difference = date.difference(now).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference == -1) {
      return 'Yesterday';
    } else if (difference > 0 && difference < 7) {
      return DateFormat('EEEE').format(date);
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  Color getPriorityColor(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'urgent':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.blue;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authBloc = context.read<AuthBloc>();

    return BlocProvider(
      create: (context) => TaskBloc()..add(FetchEmployeeTasksEvent()),
      child: Builder(
        builder: (context) {
          final taskBloc = context.read<TaskBloc>();

          return FutureBuilder<String?>(
            future: authBloc.supabaseIntegration.getCurrentUserFullName(),
            builder: (context, snapshot) {
              final fullName = snapshot.data ?? 'User';

              return BlocListener<TaskBloc, TaskState>(
                  listener: (context, state) {
                    if (state is ErrorState) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: ${state.msg}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: BlocBuilder<TaskBloc, TaskState>(
                    builder: (context, state) {
                      if (state is LoadingTaskState) {
                        return Scaffold(
                          body: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final tasks = state is TasksLoadedState ? state.tasks : <Tasks>[];
                      final tasksByStatus = taskBloc.groupTasksByStatus(tasks);

                      return DefaultTabController(
                        length: tasksByStatus.length,
                        child: Scaffold(
                          backgroundColor: AppColor.primary1,
                          body: SafeArea(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 20, top: 20, right: 20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          IconButton(
                                            onPressed: () {
                                              taskBloc.add(FetchEmployeeTasksEvent());
                                            },
                                            icon: const Icon(Icons.refresh),
                                            tooltip: 'Refresh tasks',
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        'Hello $fullName!',
                                        style: const TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.bold,
                                          color: AppColor.primary2,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      const Text(
                                        'Have a nice day.',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColor.primary6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const StatusFiltersBar(),
                                const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Text(
                                    'Progress',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: AppColor.primary2,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: TabBarView(
                                    children: tasksByStatus.keys.map((statusKey) {
                                      final statusTasks = tasksByStatus[statusKey]!;

                                      if (statusTasks.isEmpty) {
                                        return Center(
                                          child: Text(
                                            'No $statusKey tasks',
                                            style: const TextStyle(
                                              color: AppColor.primary6,
                                              fontSize: 16,
                                            ),
                                          ),
                                        );
                                      }

                                      return ListView.builder(
                                        itemCount: statusTasks.length,
                                        itemBuilder: (context, index) {
                                          final task = statusTasks[index];
                                          final statusColor = getStatusColor(
                                            task.status ?? 'pending',
                                          );
                                          final priorityColor =
                                              getPriorityColor(task.priority);

                                          return Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: ProgressTaskItem(
                                              title: task.title,
                                              date: formatDate(task.dueDate),
                                              statusIndicatorColor: priorityColor,
                                              priorityText: task.priority ?? 'medium',
                                              taskId: task.id ?? '',
                                              onCommentTap: () {
                                                CommentBottomSheet.show(
                                                  context,
                                                  task.id ?? '',
                                                  task.title,
                                                );
                                              },
                                            ),
                                          );
                                        },
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              );
            },
          );
        },
      ),
    );
  }
}
