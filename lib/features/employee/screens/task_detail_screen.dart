import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:task_manager_project/core/models/profile/profile_model.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/core/utils/task_utils.dart';
import 'package:task_manager_project/features/employee/screens/widgets/comment_bottom_sheet.dart';
import 'package:task_manager_project/features/employee/screens/widgets/comment_item.dart';
import 'package:task_manager_project/features/task/bloc/task_bloc.dart';
import 'package:task_manager_project/features/task/screens/create_edit_task.dart';

class TaskDetailScreen extends StatelessWidget {
  final String taskId;
  final Tasks? task;

  static const Color primaryColor = AppColor.primary2;

  const TaskDetailScreen({required this.taskId, this.task, super.key});

  Map<String, String> getNextStatusAndText(String? currentStatus) {
    switch (currentStatus) {
      case 'pending':
        return {
          'nextStatus': 'in_progress',
          'buttonText': 'Mark as In-progress',
        };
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
      create: (context) => TaskBloc()
        ..add(StartStreamTaskCommentsEvent(taskId: taskId)),
      child: Builder(
        builder: (context) {
          final taskBloc = context.read<TaskBloc>();

          return FutureBuilder<Map<String, dynamic>>(
            future: Future.wait([
              supabaseIntegration.getCurrentUserProfile(),
              task != null
                  ? Future.value(task!)
                  : supabaseIntegration
                        .fetchTaskById(taskId)
                        .then((data) => TasksMapper.fromMap(data!)),
            ]).then((results) => {'profile': results[0], 'task': results[1]}),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Scaffold(
                  backgroundColor: AppColor.primary1,
                  appBar: AppBar(
                    backgroundColor: AppColor.primary1,
                    elevation: 0,
                    leading: IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColor.primary2,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    title: const Text(
                      'Task Details',
                      style: TextStyle(
                        color: AppColor.primary2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  body: const Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Scaffold(
                  backgroundColor: AppColor.primary1,
                  appBar: AppBar(
                    backgroundColor: AppColor.primary1,
                    elevation: 0,
                    leading: IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColor.primary2,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    title: const Text(
                      'Task Details',
                      style: TextStyle(
                        color: AppColor.primary2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  body: Center(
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
                      ],
                    ),
                  ),
                );
              }

              final task = snapshot.data!['task'] as Tasks;
              final currentProfile = snapshot.data!['profile'] as Profile?;
              final isManager = currentProfile?.role == 'manager';
              final currentUserId = supabaseIntegration.getCurrentUserId();
              final canEdit =
                  isManager &&
                  currentUserId != null &&
                  task.createdBy == currentUserId;
              final statusInfo = getNextStatusAndText(task.status);
              final nextStatus = statusInfo['nextStatus']!;
              final buttonText = statusInfo['buttonText']!;
              final isActionable = nextStatus.isNotEmpty;
              final priorityColor = TaskUtils.getPriorityColor(task.priority);

              return Scaffold(
                backgroundColor: AppColor.primary1,
                appBar: AppBar(
                  backgroundColor: AppColor.primary1,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColor.primary2,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  title: const Text(
                    'Task Details',
                    style: TextStyle(
                      color: AppColor.primary2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  actions: [
                    if (canEdit) ...[
                      IconButton(
                        icon: const Icon(Icons.edit, color: AppColor.primary2),
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  CreateEditTask(taskid: taskId),
                            ),
                          );
                          if (result == true) {
                            Navigator.of(context).pop(true);
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text(
                                'Delete Task',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColor.primary2,
                                ),
                              ),
                              content: Text(
                                'Are you sure you want to cancel this task?',
                                style: TextStyle(
                                  color: AppColor.primary2.withOpacity(0.8),
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(),
                                  child: const Text(
                                    'Cancel',
                                    style: TextStyle(color: AppColor.primary2),
                                  ),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () {
                                    Navigator.of(dialogContext).pop();
                                    taskBloc.add(
                                      DeleteTaskEvent(taskId: taskId),
                                    );
                                  },
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
                body: BlocListener<TaskBloc, TaskState>(
                  listener: (context, state) {
                    if (state is TaskDeletedState) {
                      Navigator.of(context).pop(true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Task cancelled successfully'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else if (state is TaskStatusUpdatedState) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Task status updated to: ${state.newStatus}',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                      Navigator.of(context).pop(true);
                    } else if (state is ErrorState) {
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
                                task.title,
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
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColor.primary5.withOpacity(
                                            0.2,
                                          ),
                                          blurRadius: 5,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                      color: AppColor.primary3,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Status: ${task.status}',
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
                                      'Priority: ${task.priority}',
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
                                    .getProfileById(task.createdBy)
                                    .then((profile) => profile?.fullName),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                          ConnectionState.waiting ||
                                      !snapshot.hasData) {
                                    return Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.person_outline,
                                          color: primaryColor,
                                          size: 24,
                                        ),
                                        const SizedBox(width: 15),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Created By',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColor.primary2
                                                    .withOpacity(0.6),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    );
                                  }
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.person_outline,
                                        color: primaryColor,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 15),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Created By',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppColor.primary2
                                                  .withOpacity(0.6),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            snapshot.data!,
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
                              FutureBuilder<String?>(
                                future: supabaseIntegration
                                    .getProfileById(task.assignedTo)
                                    .then((profile) => profile?.fullName),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                          ConnectionState.waiting ||
                                      !snapshot.hasData) {
                                    return Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.assignment_ind,
                                          color: primaryColor,
                                          size: 24,
                                        ),
                                        const SizedBox(width: 15),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Assigned To',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColor.primary2
                                                    .withOpacity(0.6),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    );
                                  }
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.assignment_ind,
                                        color: primaryColor,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 15),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Assigned To',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppColor.primary2
                                                  .withOpacity(0.6),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            snapshot.data!,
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
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    color: primaryColor,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 15),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Due Date',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.primary2.withOpacity(
                                            0.6,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        TaskUtils.formatDate(task.dueDate),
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
                                task.description ?? 'No description',
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.5,
                                  color: AppColor.primary2.withOpacity(0.8),
                                ),
                              ),
                              const SizedBox(height: 30),
                              const Divider(height: 30),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Comments',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColor.primary2,
                                    ),
                                  ),
                                  if (!isManager)
                                    ElevatedButton.icon(
                                      onPressed: () => CommentBottomSheet.show(
                                        context,
                                        task.id ?? '',
                                        task.title,
                                      ),
                                      icon: const Icon(
                                        Icons.add_comment,
                                        color: AppColor.primary3,
                                      ),
                                      label: const Text(
                                        'Add Comment',
                                        style: TextStyle(
                                          color: AppColor.primary3,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColor.primary5,
                                        padding: const EdgeInsets.all(12),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 15),
                              BlocBuilder<TaskBloc, TaskState>(
                                builder: (context, state) {
                                  if (state is CommentsLoadedState) {
                                    if (state.comments.isEmpty) {
                                      return Padding(
                                        padding: const EdgeInsets.all(20.0),
                                        child: Text(
                                          'No comments yet.',
                                          style: TextStyle(
                                            color: AppColor.primary2.withValues(
                                              alpha: 0.6,
                                            ),
                                            fontSize: 14,
                                          ),
                                        ),
                                      );
                                    }
                                    return ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: state.comments.length,
                                      itemBuilder: (context, index) {
                                        final comment = state.comments[index];
                                        return CommentItem(
                                          commentData: {
                                            'id': comment.id,
                                            'task_id': comment.taskId,
                                            'user_id': comment.userId,
                                            'comment': comment.comment,
                                            'created_at': comment.createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
                                          },
                                        );
                                      },
                                    );
                                  }
                                  return const Padding(
                                    padding: EdgeInsets.all(20.0),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 50),
                            ],
                          ),
                        ),
                      ),
                      if (isActionable && !isManager)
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
                                          builder: (dialogContext) => AlertDialog(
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
                                                color: AppColor.primary2
                                                    .withOpacity(0.8),
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.of(
                                                  dialogContext,
                                                ).pop(),
                                                child: const Text(
                                                  'Cancel',
                                                  style: TextStyle(
                                                    color: AppColor.primary2,
                                                  ),
                                                ),
                                              ),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      AppColor.primary5,
                                                ),
                                                onPressed: () {
                                                  Navigator.of(
                                                    dialogContext,
                                                  ).pop();
                                                  taskBloc.add(
                                                    UpdateTaskStatusEvent(
                                                      taskId: task.id ?? '',
                                                      status: nextStatus,
                                                    ),
                                                  );
                                                },
                                                child: const Text(
                                                  'Confirm',
                                                  style: TextStyle(
                                                    color: AppColor.primary3,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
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
                ),
              );
            },
          );
        },
      ),
    );
  }
}
