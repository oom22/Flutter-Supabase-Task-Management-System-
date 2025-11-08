import 'package:flutter/material.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/features/employee/screens/widgets/status_filters_bar.dart';
import 'package:task_manager_project/features/employee/screens/widgets/task_card.dart';

class EmployeeDashboardScreen extends StatelessWidget {
  const EmployeeDashboardScreen({super.key});

  final Map<String, List<Map<String, dynamic>>> taskDataByStatus = const {
    'Pending': [
      {
        'title': 'Fix Auth Bug',
        'dueDate': 'mondy',
        'statusColor': Colors.red,
        'taskPriority': 'urgent',
        'taskId': 'TID-001',
      },
      {
        'title': 'Deploy V1.1',
        'dueDate': 'Today',
        'statusColor': Colors.red,
        'taskPriority': 'high',
        'taskId': 'TID-002',
      },
      {
        'title': 'Task C',
        'dueDate': 'Tomorrow',
        'statusColor': Colors.red,
        'taskPriority': 'medium',
        'taskId': 'TID-003',
      },
      {
        'title': 'Task D',
        'dueDate': 'Next Week',
        'statusColor': Colors.red,
        'taskPriority': 'low',
        'taskId': 'TID-004',
      },
      {
        'title': 'Task E',
        'dueDate': 'Later',
        'statusColor': Colors.red,
        'taskPriority': 'urgent',
        'taskId': 'TID-005',
      },

      {
        'title': 'Task E',
        'dueDate': 'Later',
        'statusColor': Colors.red,
        'taskPriority': 'urgent',
        'taskId': 'TID-005',
      },

      {
        'title': 'Task E',
        'dueDate': 'Later',
        'statusColor': Colors.red,
        'taskPriority': 'urgent',
        'taskId': 'TID-005',
      },

      {
        'title': 'Task E',
        'dueDate': 'Later',
        'statusColor': Colors.red,
        'taskPriority': 'urgent',
        'taskId': 'TID-005',
      },

      {
        'title': 'Task E',
        'dueDate': 'Later',
        'statusColor': Colors.red,
        'taskPriority': 'urgent',
        'taskId': 'TID-005',
      },

      {
        'title': 'Task E',
        'dueDate': 'Later',
        'statusColor': Colors.red,
        'taskPriority': 'urgent',
        'taskId': 'TID-005',
      },
    ],
    'In-progress': [
      {
        'title': 'API Integration',
        'dueDate': '12 des',
        'statusColor': Colors.orange,
        'taskPriority': 'medium',
        'taskId': 'TID-006',
      },
      {
        'title': 'UI Redesign',
        'dueDate': '15 des',
        'statusColor': Colors.orange,
        'taskPriority': 'high',
        'taskId': 'TID-007',
      },
    ],
    'Completed': [
      {
        'title': 'Database Optimization',
        'dueDate': '18 oct',
        'statusColor': Colors.green,
        'taskPriority': 'low',
        'taskId': 'TID-008',
      },
    ],
  };

  // -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: taskDataByStatus.length,
      child: Scaffold(
        backgroundColor: AppColor.primary1,

        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.person_outline),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Hello omar!',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColor.primary2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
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

              StatusFiltersBar(),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
                child: const Text(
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
                  children: taskDataByStatus.keys.map((statusKey) {
                    final tasks = taskDataByStatus[statusKey]!;

                    return ListView.builder(
                      itemCount: tasks.length,

                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ProgressTaskItem(
                            title: task['title']!,
                            date: task['dueDate']!,
                            statusIndicatorColor: task['statusColor']!,
                            priorityText: task['taskPriority'],
                            taskId: task['taskId']!,
                            onCommentTap: () {
                              _showCommentBottomSheet(
                                context,
                                task['taskId']!,
                                task['title']!,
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
  }
}

/////////////////////////
void _showCommentBottomSheet(
  BuildContext context,
  String taskId,
  String taskTitle,
) {
  TextEditingController commentController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColor.primary1,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Comment to: $taskTitle',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.primary2,
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: commentController,
              decoration: InputDecoration(
                hintText: 'Type your comment here...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: AppColor.primary2.withOpacity(0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColor.primary5,
                    width: 2,
                  ),
                ),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                String comment = commentController.text;
                if (comment.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Comment added for $taskId: $comment'),
                    ),
                  );
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary5,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Submit Comment',
                style: TextStyle(
                  color: AppColor.primary3,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
