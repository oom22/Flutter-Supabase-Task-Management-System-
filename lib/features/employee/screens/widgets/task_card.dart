import 'package:flutter/material.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/core/utils/task_utils.dart';
import 'package:task_manager_project/features/employee/screens/task_detail_screen.dart';

class ProgressTaskItem extends StatelessWidget {
  final Tasks task;
  final VoidCallback? onCommentTap;
  final VoidCallback? onTaskUpdated;

  const ProgressTaskItem({
    required this.task,
    super.key,
    this.onCommentTap,
    this.onTaskUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final priorityColor = TaskUtils.getPriorityColor(task.priority);
    final formattedDate = TaskUtils.formatDate(task.dueDate);
    final priorityText = task.priority ?? 'medium';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColor.primary3,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: AppColor.primary5,
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          InkWell(
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => TaskDetailScreen(
                    taskId: task.id ?? '',
                    task: task,
                  ),
                ),
              );
              if (result == true && onTaskUpdated != null) {
                onTaskUpdated!();
              }
            },

            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColor.primary5.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.calendar_month,
                    color: AppColor.primary5,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColor.primary2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            formattedDate,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColor.primary6,
                            ),
                          ),

                          const Spacer(),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: priorityColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: priorityColor,
                                width: 0.5,
                              ),
                            ),
                            child: Text(
                              priorityText,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: priorityColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            top: -8,
            right: -10,
            child: GestureDetector(
              onTap: onCommentTap,
              child: Padding(
                padding: const EdgeInsets.all(5.0),
                child: Icon(
                  Icons.comment_outlined,
                  color: AppColor.primary5,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
