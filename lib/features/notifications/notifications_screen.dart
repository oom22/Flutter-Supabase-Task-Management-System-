import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final supa = SupabaseIntegration(supabase: Supabase.instance.client);

    return Scaffold(
      appBar: AppBar(title: const Text('Updates')),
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
            return const Center(child: Text('No recent updates.'));
          }

          return ListView.separated(
            itemCount: tasks.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final t = tasks[i];
              final title = (t['title'] ?? 'Untitled').toString();
              final status = (t['status'] ?? '').toString();
              final updatedAtRaw = t['updated_at']?.toString();

              return FutureBuilder<Map<String, dynamic>?>(
                future: supa.fetchEmployeeNameById(t['assigned_to']),
                builder: (context, nameSnap) {
                  final name = nameSnap.data != null
                      ? nameSnap.data!['full_name']?.toString() ?? ''
                      : '';
                  return ListTile(
                    leading: const Icon(Icons.notifications),
                    title: Text(title),
                    subtitle: Text(
                      [
                        if (status.isNotEmpty) 'Status: $status',
                        if (updatedAtRaw != null) 'Updated: $updatedAtRaw',
                        if (name.isNotEmpty) 'Updated by: $name',
                      ].join(' • '),
                    ),
                    onTap: () {},
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
