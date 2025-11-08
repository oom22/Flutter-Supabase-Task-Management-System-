import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/core/utils/task_utils.dart';
import 'package:task_manager_project/features/auth/bloc/auth_bloc.dart';
import 'package:task_manager_project/features/employee/screens/widgets/status_filters_bar.dart';
import 'package:task_manager_project/features/employee/screens/widgets/task_card.dart';
import 'package:task_manager_project/features/task/screens/create_edit_task.dart';
import 'package:task_manager_project/features/task/bloc/task_bloc.dart';

class ManagerDashboardScreen extends StatelessWidget {
  const ManagerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authBloc = context.read<AuthBloc>();

    return BlocProvider(
      create: (context) => TaskBloc()..add(FetchManagerTasksEvent()),
      child: Builder(
        builder: (context) {
          final taskBloc = context.read<TaskBloc>();

          return FutureBuilder<String?>(
            future: authBloc.supabaseIntegration.getCurrentUserFullName(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting || !snapshot.hasData) {
                return Scaffold(
                  body: const Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final fullName = snapshot.data!;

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

                    if (state is ErrorState) {
                      return Scaffold(
                        body: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Error: ${state.msg}'),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: () {
                                  taskBloc.add(FetchManagerTasksEvent());
                                },
                                child: const Text('Retry'),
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
                        body: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    } else if (state is SuccessState) {
                      taskBloc.add(FetchManagerTasksEvent());
                      return Scaffold(
                        body: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final tasksByStatus = taskBloc.groupTasksByStatus(tasks);

                    if (tasks.isEmpty) {
                      return Scaffold(
                        backgroundColor: AppColor.primary1,
                        floatingActionButton: FloatingActionButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CreateEditTask(),
                              ),
                            );
                            if (result == true) {
                              taskBloc.add(FetchManagerTasksEvent());
                            }
                          },
                          backgroundColor: AppColor.primary5,
                          child: const Icon(Icons.add, color: AppColor.primary3),
                        ),
                        body: SafeArea(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 20, top: 20, right: 20),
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
                                        'No tasks yet',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: AppColor.primary2,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 40),
                                        child: Text(
                                          'You don\'t have any tasks created yet.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColor.primary6,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      ElevatedButton(
                                        onPressed: () {
                                          taskBloc.add(FetchManagerTasksEvent());
                                        },
                                        child: const Text('Refresh'),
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
                        floatingActionButton: FloatingActionButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CreateEditTask(),
                              ),
                            );
                            if (result == true) {
                              taskBloc.add(FetchManagerTasksEvent());
                            }
                          },
                          backgroundColor: AppColor.primary5,
                          child: const Icon(Icons.add, color: AppColor.primary3),
                        ),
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
                                            taskBloc.add(FetchManagerTasksEvent());
                                          },
                                          icon: const Icon(Icons.refresh),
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
                                      'Manage your team tasks.',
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
                                  'All Tasks',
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

                                        return Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: ProgressTaskItem(
                                            task: task,
                                            onCommentTap: () {
                                              // TODO: Show comments for manager
                                            },
                                            onTaskUpdated: () {
                                              taskBloc.add(FetchManagerTasksEvent());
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

