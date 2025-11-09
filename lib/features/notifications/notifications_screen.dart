import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/core/utils/task_utils.dart';
import 'package:task_manager_project/features/employee/screens/task_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  Color _getStatusColor(String status) {
    if (status.toLowerCase() == 'completed' || status.toLowerCase() == 'done') {
      return AppColor.statusCompleted;
    } else if (status.toLowerCase() == 'in progress') {
      return AppColor.statusInProgress;
    }
    return AppColor.statuspending;
  }

  @override
  Widget build(BuildContext context) {
    final supa = SupabaseIntegration(supabase: Supabase.instance.client);

    return Scaffold(
      backgroundColor: AppColor.primary1,
      appBar: AppBar(
        title: const Text(
          'My notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: AppColor.primary1,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: supa.fetchUpdatedTasks(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }

          final tasks = snap.data ?? const <Map<String, dynamic>>[];
          if (tasks.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 50, color: Colors.grey),
                  SizedBox(height: 10),
                  Text(
                    'There are no notifications at the moment.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: tasks.length,
            itemBuilder: (context, i) {
              final t = tasks[i];
              final title = (t['title'] ?? 'Untitled').toString();
              final status = (t['status'] ?? 'Unknown').toString();
              final iso = t['updated_at']?.toString();
              final updatedAtDt = iso != null
                  ? DateTime.tryParse(iso)?.toLocal()
                  : null;
              final updatedAtText = TaskUtils.formatDate(updatedAtDt);
              final statusColor = _getStatusColor(status);

              return FutureBuilder<Map<String, dynamic>?>(
                future: supa.fetchEmployeeNameById(t['assigned_to']),
                builder: (context, nameSnap) {
                  final name = nameSnap.data != null
                      ? nameSnap.data!['full_name']?.toString() ?? 'N/A'
                      : 'Loading...';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primary5.withOpacity(0.3),
                            spreadRadius: 1,
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Card(
                        elevation: 0,

                        color: AppColor.primary3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    TaskDetailScreen(taskId: t['id']),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.task,
                                      size: 24,
                                      color: AppColor.primary5,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          color: statusColor,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 20, thickness: 0.5),

                                _buildInfoRow(
                                  icon: Icons.schedule,
                                  label: 'Updated:',
                                  value: updatedAtText,
                                ),
                                const SizedBox(height: 8),

                                _buildInfoRow(
                                  icon: Icons.person,
                                  label: 'By:',
                                  value: name,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColor.primary5),
        const SizedBox(width: 8),
        Text(
          '$label ',
          style: TextStyle(
            fontSize: 13,
            color: AppColor.primary5,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            color: AppColor.primary2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
