import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/core/utils/task_utils.dart';
import 'package:task_manager_project/features/task/bloc/task_bloc.dart';

class TaskDetailScreen extends StatelessWidget {
  final String taskId;
  final Tasks? task;

  static const Color primaryColor = AppColor.primary2;

  const TaskDetailScreen({
    required this.taskId,
    this.task,
    super.key,
  });

  Map<String, String> getNextStatusAndText(String? currentStatus) {
    switch (currentStatus) {
      case 'pending':
        return {'nextStatus': 'in_progress', 'buttonText': 'Mark as In-progress'};
      case 'in_progress':
        return {'nextStatus': 'completed', 'buttonText': 'Mark as Completed'};
      case 'completed':
        return {'nextStatus': '', 'buttonText': 'Task is Completed'};
      default:
        return {'nextStatus': '', 'buttonText': 'No Action Available'};
    }
  }

  @override
  Widget build(BuildContext context) {
    final supabaseIntegration = GetIt.I<SupabaseIntegration>();

    return BlocProvider(
      create: (context) => TaskBloc(),
      child: Builder(
        builder: (context) {
          final currentTask = task;
          final taskBloc = context.read<TaskBloc>();

    return Scaffold(
      backgroundColor: AppColor.primary1,
      appBar: AppBar(
        backgroundColor: AppColor.primary1,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.primary2),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Task Details',
          style: TextStyle(
            color: AppColor.primary2,
            fontWeight: FontWeight.bold,
          ),
        ),
            ),
            body: currentTask == null
                ? FutureBuilder<Map<String, dynamic>?>(
                    future: supabaseIntegration.fetchTaskById(taskId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (snapshot.hasError || snapshot.data == null) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 64,
                                color: AppColor.primary6,
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Error loading task',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: AppColor.primary2,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: const Text('Go Back'),
                              ),
                            ],
                          ),
                        );
                      }

                      final taskData = snapshot.data!;
                      final loadedTask = TasksMapper.fromMap(taskData);
                      final statusInfo = getNextStatusAndText(loadedTask.status);
                      final nextStatus = statusInfo['nextStatus']!;
                      final buttonText = statusInfo['buttonText']!;
                      final isActionable = nextStatus.isNotEmpty;
                      final priorityColor = TaskUtils.getPriorityColor(loadedTask.priority);

                      return BlocListener<TaskBloc, TaskState>(
                        listener: (context, state) {
                          if (state is SuccessState) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('The Task status was successfully updated to: $nextStatus'),
                                backgroundColor: AppColor.primary5,
                              ),
                            );
                          } else if (state is ErrorState) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: ${state.msg}'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                                      loadedTask.title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColor.primary2,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Container(
                                          padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColor.primary3,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                                            'Status: ${loadedTask.status ?? 'pending'}',
                                            style: const TextStyle(
                      color: AppColor.primary2,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                                          padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: priorityColor.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                                            'Priority: ${loadedTask.priority ?? 'medium'}',
                    style: TextStyle(
                      color: priorityColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
                                    FutureBuilder<String?>(
                                      future: supabaseIntegration
                                          .getProfileById(loadedTask.createdBy)
                                          .then((profile) => profile?.fullName),
                                      builder: (context, snapshot) {
                                        final assignedByName = snapshot.data ?? 'Unknown';
                                        return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                                            const Icon(Icons.person_outline, color: primaryColor, size: 24),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assigned By',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColor.primary2.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                                                  assignedByName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColor.primary2,
                      ),
                    ),
                  ],
                ),
              ],
                                        );
                                      },
            ),
            const Divider(height: 30),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                                        const Icon(Icons.calendar_today_outlined, color: primaryColor, size: 24),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Due Date',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColor.primary2.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                                              TaskUtils.formatDate(loadedTask.dueDate),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColor.primary2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 30),
            const Text(
              'Description:',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColor.primary2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
                                      loadedTask.description ?? 'No description',
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: AppColor.primary2.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
                            ),
                            if (isActionable)
                              BlocBuilder<TaskBloc, TaskState>(
                                builder: (context, state) {
                                  final isLoading = state is LoadingTaskState;

                                  return Padding(
                                    padding: const EdgeInsets.all(20.0),
              child: ElevatedButton(
                                      onPressed: isLoading
                                          ? null
                                          : () {
                                              showDialog(
                                                context: context,
                                                builder: (dialogContext) {
                                                  return AlertDialog(
                                                    title: const Text(
                                                      'Confirm the status change',
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        color: AppColor.primary2,
                                                      ),
                                                    ),
                                                    content: Text(
                                                      'Are you sure you want to change the task status to "$nextStatus"?',
                                                      style: TextStyle(
                                                        color: AppColor.primary2.withOpacity(0.8),
                                                      ),
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        child: const Text(
                                                          'Cancel',
                                                          style: TextStyle(color: AppColor.primary2),
                                                        ),
                                                        onPressed: () {
                                                          Navigator.of(dialogContext).pop();
                                                        },
                                                      ),
                                                      ElevatedButton(
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: AppColor.primary5,
                                                        ),
                onPressed: () {
                                                          Navigator.of(dialogContext).pop();
                                                          taskBloc.add(
                                                            UpdateTaskStatusEvent(
                                                              taskId: loadedTask.id ?? '',
                                                              status: nextStatus,
                                                            ),
                                                          );
                                                        },
                                                        child: const Text(
                                                          'Confirm',
                                                          style: TextStyle(color: AppColor.primary3),
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primary5,
                  padding: const EdgeInsets.all(15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
                                      child: isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppColor.primary3,
                                              ),
                                            )
                                          : Text(
                  buttonText,
                                              style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColor.primary3,
                  ),
                ),
              ),
                                  );
                                },
                              ),
                          ],
                        ),
                      );
                    },
                  )
                : Builder(
                    builder: (context) {
                      final statusInfo = getNextStatusAndText(currentTask!.status);
                      final nextStatus = statusInfo['nextStatus']!;
                      final buttonText = statusInfo['buttonText']!;
                      final isActionable = nextStatus.isNotEmpty;
                      final priorityColor = TaskUtils.getPriorityColor(currentTask.priority);

                      return BlocListener<TaskBloc, TaskState>(
                        listener: (context, state) {
                          if (state is SuccessState) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('The Task status was successfully updated to: $nextStatus'),
                                backgroundColor: AppColor.primary5,
                              ),
                            );
                          } else if (state is ErrorState) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: ${state.msg}'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      currentTask.title,
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: AppColor.primary2,
                                      ),
                                    ),
                                    const SizedBox(height: 15),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(15),
                                          decoration: BoxDecoration(
                                            color: AppColor.primary3,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            'Status: ${currentTask.status ?? 'pending'}',
                                            style: const TextStyle(
                                              color: AppColor.primary2,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: priorityColor.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: priorityColor.withOpacity(0.5),
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            'Priority: ${currentTask.priority ?? 'medium'}',
                                            style: TextStyle(
                                              color: priorityColor,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 25),
                                    FutureBuilder<String?>(
                                      future: supabaseIntegration
                                          .getProfileById(currentTask.createdBy)
                                          .then((profile) => profile?.fullName),
                                      builder: (context, snapshot) {
                                        final assignedByName = snapshot.data ?? 'Unknown';
                                        return Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Icon(Icons.person_outline, color: primaryColor, size: 24),
                                            const SizedBox(width: 15),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Assigned By',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: AppColor.primary2.withOpacity(0.6),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  assignedByName,
                                                  style: const TextStyle(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColor.primary2,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    const Divider(height: 30),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(Icons.calendar_today_outlined, color: primaryColor, size: 24),
                                        const SizedBox(width: 15),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Due Date',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColor.primary2.withOpacity(0.6),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              TaskUtils.formatDate(currentTask.dueDate),
                                              style: const TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w600,
                                                color: AppColor.primary2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 30),
                                    const Text(
                                      'Description:',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: AppColor.primary2,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      currentTask.description ?? 'No description',
                                      style: TextStyle(
                                        fontSize: 16,
                                        height: 1.5,
                                        color: AppColor.primary2.withOpacity(0.8),
                                      ),
                                    ),
                                    const SizedBox(height: 50),
                                  ],
                                ),
                              ),
                            ),
                            if (isActionable)
                              BlocBuilder<TaskBloc, TaskState>(
                                builder: (context, state) {
                                  final isLoading = state is LoadingTaskState;

                                  return Padding(
                                    padding: const EdgeInsets.all(20.0),
                                    child: ElevatedButton(
                                      onPressed: isLoading
                                          ? null
                                          : () {
  showDialog(
    context: context,
                                                builder: (dialogContext) {
      return AlertDialog(
        title: const Text(
          'Confirm the status change',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColor.primary2,
          ),
        ),
        content: Text(
                                                      'Are you sure you want to change the task status to "$nextStatus"?',
                                                      style: TextStyle(
                                                        color: AppColor.primary2.withOpacity(0.8),
                                                      ),
        ),
        actions: [
          TextButton(
            child: const Text(
                                                          'Cancel',
              style: TextStyle(color: AppColor.primary2),
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
          ),
          ElevatedButton(
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: AppColor.primary5,
                                                        ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
                                                          taskBloc.add(
                                                            UpdateTaskStatusEvent(
                                                              taskId: currentTask.id ?? '',
                                                              status: nextStatus,
                                                            ),
                                                          );
                                                        },
                                                        child: const Text(
                                                          'Confirm',
                                                          style: TextStyle(color: AppColor.primary3),
            ),
          ),
        ],
      );
    },
  );
                                            },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColor.primary5,
                                        padding: const EdgeInsets.all(15),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        elevation: 5,
                                      ),
                                      child: isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppColor.primary3,
                                              ),
                                            )
                                          : Text(
                                              buttonText,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: AppColor.primary3,
                                              ),
                                            ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}