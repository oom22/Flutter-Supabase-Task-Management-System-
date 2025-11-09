import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/features/auth/bloc/auth_bloc.dart';
import 'package:task_manager_project/features/auth/screens/sign_in.dart';
import 'package:task_manager_project/features/employee/screens/widgets/comment_bottom_sheet.dart';
import 'package:task_manager_project/features/employee/screens/widgets/status_filters_bar.dart';
import 'package:task_manager_project/features/employee/screens/widgets/task_card.dart';
import 'package:task_manager_project/features/task/bloc/task_bloc.dart';

class EmployeeDashboardScreen extends StatelessWidget {
  const EmployeeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authBloc = context.read<AuthBloc>();

    return BlocProvider(
      create: (context) => TaskBloc()..add(StartStreamEmployeeTasksEvent()),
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
                        body: const Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (state is ErrorState) {
                      return Scaffold(
                        body: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 64,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Error: ${state.msg}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColor.primary2,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    List<Tasks> tasks = <Tasks>[];

                    if (state is TasksLoadedState) {
                      tasks = state.tasks;
                    } else if (state is TaskInitial) {
                      return Scaffold(
                        body: const Center(child: CircularProgressIndicator()),
                      );
                    }

                    final tasksByStatus = taskBloc.groupTasksByStatus(tasks);

                    if (tasks.isEmpty) {
                      return Scaffold(
                        backgroundColor: AppColor.primary1,
                        appBar: AppBar(
                          backgroundColor: AppColor.primary1,
                          elevation: 0,
                          automaticallyImplyLeading: false,
                          actions: [
                            IconButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text(
                                      'Sign Out',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColor.primary2,
                                      ),
                                    ),
                                    content: Text(
                                      'Are you sure you want to Sign Out?',
                                      style: TextStyle(
                                        color: AppColor.primary2
                                            .withValues(alpha: 0.8),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(dialogContext).pop(),
                                        child: const Text(
                                          'Cancel',
                                          style: TextStyle(
                                            color: AppColor.primary2,
                                          ),
                                        ),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                        ),
                                        onPressed: () async {
                                          Navigator.of(dialogContext).pop();
                                          await Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const LoginInScreen(),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'Sign Out',
                                          style: TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.logout_outlined,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                        body: SafeArea(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 20,
                                  top: 20,
                                  right: 20,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Hello $fullName!',
                                      style: const TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                        color: AppColor.primary2,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.task_alt,
                                        size: 64,
                                        color: AppColor.primary6,
                                      ),
                                      const SizedBox(height: 20),
                                      const Text(
                                        'No tasks assigned yet',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: AppColor.primary2,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 40,
                                        ),
                                        child: Text(
                                          'You don\'t have any tasks assigned to you.\nAsk your manager to assign tasks to you.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColor.primary6,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                      return DefaultTabController(
                      length: tasksByStatus.length,
                      child: Scaffold(
                        backgroundColor: AppColor.primary1,
                        appBar: AppBar(
                          backgroundColor: AppColor.primary1,
                          elevation: 0,
                          automaticallyImplyLeading: false,
                          actions: [
                            IconButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text(
                                      'Sign Out',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColor.primary2,
                                      ),
                                    ),
                                    content: Text(
                                      'Are you sure you want to Sign Out?',
                                      style: TextStyle(
                                        color: AppColor.primary2
                                            .withValues(alpha: 0.8),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(dialogContext).pop(),
                                        child: const Text(
                                          'Cancel',
                                          style: TextStyle(
                                            color: AppColor.primary2,
                                          ),
                                        ),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                        ),
                                        onPressed: () async {
                                          Navigator.of(dialogContext).pop();
                                          await Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const LoginInScreen(),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'Sign Out',
                                          style: TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.logout_outlined,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                        body: SafeArea(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 20,
                                  top: 20,
                                  right: 20,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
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
                                  'My Tasks',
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
                                    final statusTasks =
                                        tasksByStatus[statusKey]!;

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

                                        return Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: ProgressTaskItem(
                                            task: task,

                                            onTaskUpdated: () {
                                              taskBloc.add(
                                                StartStreamEmployeeTasksEvent(),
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
