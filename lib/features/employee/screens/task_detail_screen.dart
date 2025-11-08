import 'package:flutter/material.dart';
import 'package:task_manager_project/core/theme/app_color.dart';

class TaskDetailScreen extends StatelessWidget {
  final String taskId;

  final Map<String, dynamic> taskDetails = const {
    'title': 'API Integration for Payment Gateway',
    'description':
        'Implement RESTful API endpoints for secure payment processing (Stripe/PayPal). Ensure proper error handling and logging for transactions.',
    'dueDate': '2025-11-20',
    'priority': 'High',
    'status': 'Completed',
    'assignedBy': 'Project Manager (Alice Smith)',
    'priorityColor': Colors.red,
  };

  static const Color primaryColor = AppColor.primary2;

  const TaskDetailScreen({required this.taskId, super.key});

  @override
  Widget build(BuildContext context) {
    final statusInfo = _getNextStatusAndText(taskDetails['status']!);
    final nextStatus = statusInfo['nextStatus']!;
    final buttonText = statusInfo['buttonText']!;
    final bool isActionable = nextStatus.isNotEmpty;
    final Color priorityColor = taskDetails['priorityColor'];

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
        actions: const [],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              taskDetails['title']!,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColor.primary2,
              ),
            ),
            const SizedBox(height: 15),

            Row(
              children: [
                // Status Chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primary3,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Status: ${taskDetails['status']}',
                    style: TextStyle(
                      color: AppColor.primary2,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Priority Chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: priorityColor.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'Priority: ${taskDetails['priority']}',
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

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.person_outline, color: primaryColor, size: 24),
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
                      taskDetails['assignedBy'],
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

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  color: primaryColor,
                  size: 24,
                ),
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
                      taskDetails['dueDate'],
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
              taskDetails['description']!,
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

      bottomNavigationBar: isActionable
          ? Padding(
              padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 50.0),
              child: ElevatedButton(
                onPressed: () {
                  _showConfirmationDialog(context, nextStatus, buttonText);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primary5,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  buttonText,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColor.primary3,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

void _showConfirmationDialog(
  BuildContext context,
  String nextStatus,
  String buttonText,
) {
  if (nextStatus.isEmpty) return;

  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text(
          'Confirm the status change',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColor.primary2,
          ),
        ),
        content: Text(
          'Are you sure you want to change the task status to "$nextStatus"؟',
          style: TextStyle(color: AppColor.primary2.withOpacity(0.8)),
        ),
        actions: [
          TextButton(
            child: const Text(
              'cansel',
              style: TextStyle(color: AppColor.primary2),
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColor.primary5),
            onPressed: () {
              Navigator.of(dialogContext).pop();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'The Task status was successfully updated to: $nextStatus',
                  ),
                  backgroundColor: AppColor.primary5,
                ),
              );

              Navigator.of(context).pop();
            },
            child: Text(
              'Confirm $buttonText',
              style: const TextStyle(color: AppColor.primary3),
            ),
          ),
        ],
      );
    },
  );
}

Map<String, String> _getNextStatusAndText(String currentStatus) {
  if (currentStatus == 'Pending') {
    return {'nextStatus': 'In-progress', 'buttonText': 'Mark as In-progress'};
  } else if (currentStatus == 'In-progress') {
    return {'nextStatus': 'Completed', 'buttonText': 'Mark as Completed'};
  } else if (currentStatus == 'Completed') {
    return {'nextStatus': '', 'buttonText': 'Task is Completed'};
  }
  return {'nextStatus': '', 'buttonText': 'No Action Available'};
}
