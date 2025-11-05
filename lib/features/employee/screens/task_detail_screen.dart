import 'package:flutter/material.dart';

class TaskDetailScreen extends StatelessWidget {
  final String taskId;

  final Map<String, dynamic> taskDetails = const {
    'title': 'API Integration for Payment Gateway',
    'description':
        'Implement RESTful API endpoints for secure payment processing (Stripe/PayPal). Ensure proper error handling and logging for transactions.',
    'dueDate': '2025-11-20',
    'priority': 'High',
    'status': 'In-progress',
    'assignedBy': 'Project Manager (Alice Smith)',
    'priorityColor': Colors.red,
  };

  static const Color primaryColor = Color(0xFF673AB7);

  const TaskDetailScreen({required this.taskId, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F1F1F)),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Task Details',
          style: TextStyle(
            color: Color(0xFF1F1F1F),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF1F1F1F)),
            onPressed: () {},
          ),
        ],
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
                color: Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 15),

            Row(
              children: [
                _buildChip(
                  label: 'Status: ${taskDetails['status']}',
                  color: primaryColor.withOpacity(0.1),
                  textColor: primaryColor,
                  borderColor: primaryColor.withOpacity(0.5),
                ),
                const SizedBox(width: 10),
                _buildChip(
                  label: 'Priority: ${taskDetails['priority']}',
                  color: taskDetails['priorityColor'].withOpacity(0.1),
                  textColor: taskDetails['priorityColor'],
                  borderColor: taskDetails['priorityColor'].withOpacity(0.5),
                ),
              ],
            ),
            const SizedBox(height: 25),

            _buildInfoRow(
              icon: Icons.person_outline,
              label: 'Assigned By',
              value: taskDetails['assignedBy'],
            ),
            const Divider(height: 30),
            _buildInfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Due Date',
              value: taskDetails['dueDate'],
            ),
            const Divider(height: 30),

            const Text(
              'Description:',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              taskDetails['description']!,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Colors.grey[700],
              ),
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Task marked as Completed!')),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 5,
          ),
          child: const Text(
            'Mark as Completed',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required Color color,
    required Color textColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: primaryColor, size: 24),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F1F1F),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
