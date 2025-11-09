import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/core/utils/task_utils.dart';
import 'package:task_manager_project/features/auth/bloc/auth_bloc.dart';
import 'package:task_manager_project/features/auth/screens/sign_in.dart';
import 'package:task_manager_project/features/employee/screens/widgets/status_filters_bar.dart';
import 'package:task_manager_project/features/employee/screens/widgets/task_card.dart';
import 'package:task_manager_project/features/notifications/notifications_screen.dart';
import 'package:task_manager_project/features/task/screens/create_edit_task.dart';
import 'package:task_manager_project/features/task/bloc/task_bloc.dart';

class ManagerDashboardScreen extends StatelessWidget {
  const ManagerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authBloc = context.read<AuthBloc>();

    return BlocProvider(
      create: (context) => TaskBloc()..add(StartStreamManagerTasksEvent()),
      child: Builder(
        builder: (context) {
          final taskBloc = context.read<TaskBloc>();

          return FutureBuilder<String?>(
            future: authBloc.supabaseIntegration.getCurrentUserFullName(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting ||
                  !snapshot.hasData) {
                return Scaffold(
                  body: const Center(child: CircularProgressIndicator()),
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
                    final overdueCount = tasks
                        .where(
                          (task) =>
                              TaskUtils.isOverdue(task.dueDate, task.status),
                        )
                        .length;

                    if (tasks.isEmpty) {
                      return Scaffold(
                        backgroundColor: AppColor.primary1,
                        appBar: AppBar(
                          backgroundColor: AppColor.primary1,
                          elevation: 0,
                          automaticallyImplyLeading: false,
                          actions: [
                            IconButton(
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const NotificationsScreen(),
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.notifications,
                                color: AppColor.primary2,
                              ),
                            ),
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
                        floatingActionButton: FloatingActionButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CreateEditTask(),
                              ),
                            );
                            if (result == true) {
                              taskBloc.add(StartStreamManagerTasksEvent());
                            }
                          },
                          backgroundColor: AppColor.primary5,
                          child: const Icon(
                            Icons.add,
                            color: AppColor.primary3,
                          ),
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
                                        'No tasks yet',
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
                                          'You don\'t have any tasks created yet.',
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
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const NotificationsScreen(),
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.notifications,
                                color: AppColor.primary2,
                              ),
                            ),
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
                        floatingActionButton: FloatingActionButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CreateEditTask(),
                              ),
                            );
                            if (result == true) {
                              taskBloc.add(StartStreamManagerTasksEvent());
                            }
                          },
                          backgroundColor: AppColor.primary5,
                          child: const Icon(
                            Icons.add,
                            color: AppColor.primary3,
                          ),
                        ),
                        body: SafeArea(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 10),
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
                                    const SizedBox(height: 20),
                                    Row(
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: Column(
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            12,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.red
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                        border: Border.all(
                                                          color: Colors.red
                                                              .withOpacity(0.3),
                                                          width: 1,
                                                        ),
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              const Icon(
                                                                Icons.pending,
                                                                color:
                                                                    Colors.red,
                                                                size: 18,
                                                              ),
                                                              const SizedBox(
                                                                width: 4,
                                                              ),
                                                              Expanded(
                                                                child: Text(
                                                                  '${tasksByStatus['Pending']?.length ?? 0}',
                                                                  style: const TextStyle(
                                                                    fontSize:
                                                                        18,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: Colors
                                                                        .red,
                                                                  ),
                                                                  textAlign:
                                                                      TextAlign
                                                                          .end,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                            height: 6,
                                                          ),
                                                          Text(
                                                            'Pending',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color: AppColor
                                                                  .primary2
                                                                  .withOpacity(
                                                                    0.7,
                                                                  ),
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            12,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.orange
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                        border: Border.all(
                                                          color: Colors.orange
                                                              .withOpacity(0.3),
                                                          width: 1,
                                                        ),
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              const Icon(
                                                                Icons.sync,
                                                                color: Colors
                                                                    .orange,
                                                                size: 18,
                                                              ),
                                                              const SizedBox(
                                                                width: 4,
                                                              ),
                                                              Expanded(
                                                                child: Text(
                                                                  '${tasksByStatus['In-progress']?.length ?? 0}',
                                                                  style: const TextStyle(
                                                                    fontSize:
                                                                        18,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: Colors
                                                                        .orange,
                                                                  ),
                                                                  textAlign:
                                                                      TextAlign
                                                                          .end,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                            height: 6,
                                                          ),
                                                          Text(
                                                            'In Progress',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color: AppColor
                                                                  .primary2
                                                                  .withOpacity(
                                                                    0.7,
                                                                  ),
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            12,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.green
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                        border: Border.all(
                                                          color: Colors.green
                                                              .withOpacity(0.3),
                                                          width: 1,
                                                        ),
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              const Icon(
                                                                Icons
                                                                    .check_circle,
                                                                color: Colors
                                                                    .green,
                                                                size: 18,
                                                              ),
                                                              const SizedBox(
                                                                width: 4,
                                                              ),
                                                              Expanded(
                                                                child: Text(
                                                                  '${tasksByStatus['Completed']?.length ?? 0}',
                                                                  style: const TextStyle(
                                                                    fontSize:
                                                                        18,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: Colors
                                                                        .green,
                                                                  ),
                                                                  textAlign:
                                                                      TextAlign
                                                                          .end,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                            height: 6,
                                                          ),
                                                          Text(
                                                            'Completed',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color: AppColor
                                                                  .primary2
                                                                  .withOpacity(
                                                                    0.7,
                                                                  ),
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            12,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: AppColor.primary5
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                        border: Border.all(
                                                          color: AppColor
                                                              .primary5
                                                              .withOpacity(0.3),
                                                          width: 1,
                                                        ),
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Icon(
                                                                Icons.task,
                                                                color: AppColor
                                                                    .primary5,
                                                                size: 18,
                                                              ),
                                                              const SizedBox(
                                                                width: 4,
                                                              ),
                                                              Expanded(
                                                                child: Text(
                                                                  '${tasks.length}',
                                                                  style: TextStyle(
                                                                    fontSize:
                                                                        18,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: AppColor
                                                                        .primary5,
                                                                  ),
                                                                  textAlign:
                                                                      TextAlign
                                                                          .end,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                            height: 6,
                                                          ),
                                                          Text(
                                                            'Total',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color: AppColor
                                                                  .primary2
                                                                  .withOpacity(
                                                                    0.7,
                                                                  ),
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          flex: 1,
                                          child: Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: AppColor.primary3,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: AppColor.primary5
                                                    .withOpacity(0.3),
                                                width: 1,
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SizedBox(
                                                  height: 70,
                                                  child: PieChart(
                                                    PieChartData(
                                                      sectionsSpace: 2,
                                                      centerSpaceRadius: 20,
                                                      sections: [
                                                        PieChartSectionData(
                                                          value:
                                                              (tasksByStatus['Pending']
                                                                          ?.length ??
                                                                      0)
                                                                  .toDouble(),
                                                          color: Colors.red,
                                                          title:
                                                              (tasksByStatus['Pending']
                                                                          ?.length ??
                                                                      0) >
                                                                  0
                                                              ? '${tasksByStatus['Pending']?.length ?? 0}'
                                                              : '',
                                                          radius: 27,
                                                          titleStyle:
                                                              const TextStyle(
                                                                fontSize: 9,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                        ),
                                                        PieChartSectionData(
                                                          value:
                                                              (tasksByStatus['In-progress']
                                                                          ?.length ??
                                                                      0)
                                                                  .toDouble(),
                                                          color: Colors.orange,
                                                          title:
                                                              (tasksByStatus['In-progress']
                                                                          ?.length ??
                                                                      0) >
                                                                  0
                                                              ? '${tasksByStatus['In-progress']?.length ?? 0}'
                                                              : '',
                                                          radius: 27,
                                                          titleStyle:
                                                              const TextStyle(
                                                                fontSize: 9,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                        ),
                                                        PieChartSectionData(
                                                          value:
                                                              (tasksByStatus['Completed']
                                                                          ?.length ??
                                                                      0)
                                                                  .toDouble(),
                                                          color: Colors.green,
                                                          title:
                                                              (tasksByStatus['Completed']
                                                                          ?.length ??
                                                                      0) >
                                                                  0
                                                              ? '${tasksByStatus['Completed']?.length ?? 0}'
                                                              : '',
                                                          radius: 27,
                                                          titleStyle:
                                                              const TextStyle(
                                                                fontSize: 9,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Wrap(
                                                  alignment:
                                                      WrapAlignment.center,
                                                  spacing: 8,
                                                  runSpacing: 4,
                                                  children: [
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Container(
                                                          width: 8,
                                                          height: 8,
                                                          decoration:
                                                              const BoxDecoration(
                                                                color:
                                                                    Colors.red,
                                                                shape: BoxShape
                                                                    .circle,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          width: 4,
                                                        ),
                                                        Text(
                                                          'Pending',
                                                          style: TextStyle(
                                                            fontSize: 9,
                                                            color: AppColor
                                                                .primary2
                                                                .withOpacity(
                                                                  0.7,
                                                                ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Container(
                                                          width: 8,
                                                          height: 8,
                                                          decoration:
                                                              const BoxDecoration(
                                                                color: Colors
                                                                    .orange,
                                                                shape: BoxShape
                                                                    .circle,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          width: 4,
                                                        ),
                                                        Text(
                                                          'Progress',
                                                          style: TextStyle(
                                                            fontSize: 9,
                                                            color: AppColor
                                                                .primary2
                                                                .withOpacity(
                                                                  0.7,
                                                                ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Container(
                                                          width: 8,
                                                          height: 8,
                                                          decoration:
                                                              const BoxDecoration(
                                                                color: Colors
                                                                    .green,
                                                                shape: BoxShape
                                                                    .circle,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          width: 4,
                                                        ),
                                                        Text(
                                                          'Done',
                                                          style: TextStyle(
                                                            fontSize: 9,
                                                            color: AppColor
                                                                .primary2
                                                                .withOpacity(
                                                                  0.7,
                                                                ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (overdueCount > 0) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: Colors.red,
                                            width: 2,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.warning_amber_rounded,
                                              color: Colors.red,
                                              size: 32,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    'Overdue Tasks',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                  Text(
                                                    '$overdueCount task${overdueCount > 1 ? 's' : ''} need attention',
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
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
                                                StartStreamManagerTasksEvent(),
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
