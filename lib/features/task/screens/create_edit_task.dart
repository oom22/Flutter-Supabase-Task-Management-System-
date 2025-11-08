import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/features/task/bloc/task_bloc.dart';
import 'package:task_manager_project/widgets/custom_field';

class CreateEditTask extends StatelessWidget {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController statusController = TextEditingController();
  final TextEditingController priorityController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  final TextEditingController assigndToController = TextEditingController();

  final String? taskid;

  final List<String> statusOptions = ['pending', 'in_progress', 'completed'];
  final List<String> priorityOptions = ['low', 'medium', 'high', 'urgent'];

  CreateEditTask({this.taskid, super.key});

  Future<Map<String, dynamic>?> loadTask(String id) async {
    final data = await Supabase.instance.client
        .from('tasks')
        .select('title, description, status, priority, due_date, assigned_to')
        .eq('id', id)
        .single();
    return data;
  }

  Future<void> pickDate(BuildContext context) async {
    final results = await showCalendarDatePicker2Dialog(
      context: context,
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.single,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 3650)),
        okButton: Text('Ok'),
        cancelButton: Text('Cancel'),
      ),
      dialogSize: const Size(325, 400),
    );

    if (results != null && results.isNotEmpty && results.first != null) {
      final picked = results.first!;
      dueDateController.text = picked.toIso8601String().split('T').first;
    }
  }

  void fillControllersOnce(Map<String, dynamic>? t) {
    if (t == null) return;
    titleController.text = (t['title']).toString();

    if (descriptionController.text.isEmpty) {
      descriptionController.text = (t['description']).toString();

      statusController.text = (t['status']).toString();

      priorityController.text = (t['priority']).toString();
    }
    assigndToController.text = (t['assigned_to']).toString();

    final due = t['due_date'];
    if (due != null && due.toString().isNotEmpty) {
      // Handle either string or DateTime from Supabase
      final dt = due is DateTime ? due : DateTime.tryParse(due.toString());
      if (dt != null) {
        dueDateController.text = dt.toIso8601String().split('T').first;
      }
    }
  }

  Widget form(BuildContext context) {
    final bloc = context.read<TaskBloc>();

    return Column(
      children: [
        CustomField(hint: "title", label: 'title', controller: titleController),
        CustomField(
          hint: "description",
          label: 'description',
          controller: descriptionController,
        ),

        DropdownMenu<String>(
          label: const Text('priority'),
          initialSelection: priorityController.text.isEmpty
              ? null
              : priorityController.text,
          dropdownMenuEntries: priorityOptions
              .map((s) => DropdownMenuEntry<String>(value: s, label: s))
              .toList(),
          onSelected: (value) {
            priorityController.text = value ?? '';
          },
        ),

        GestureDetector(
          onTap: () async {
            await pickDate(context);
          },
          child: AbsorbPointer(
            child: CustomField(
              hint: "YYYY-MM-DD",
              label: 'due date',
              controller: dueDateController,
            ),
          ),
        ),

        const SizedBox(height: 12),

        FutureBuilder<List<Map<String, dynamic>>>(
          future: Supabase.instance.client
              .from('profiles')
              .select()
              .eq('role', 'employee'),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const DropdownMenu<String>(dropdownMenuEntries: []);
            }

            if (snap.hasError) {
              return Text('Error: ${snap.error}');
            }

            final rows = snap.data ?? <Map<String, dynamic>>[];
            final entries = rows.map((r) {
              final id = (r['id'] ?? '').toString();
              final label = (r['full_name'] ?? r['email'] ?? id).toString();
              return DropdownMenuEntry<String>(value: id, label: label);
            }).toList();

            return DropdownMenu<String>(
              label: const Text('assigned to'),
              dropdownMenuEntries: entries,
              onSelected: (value) => assigndToController.text = value ?? '',
              initialSelection: assigndToController.text.isEmpty
                  ? null
                  : assigndToController.text,
            );
          },
        ),

        const SizedBox(height: 16),

        ElevatedButton(
          onPressed: () {
            DateTime? dueDate;
            if (dueDateController.text.isNotEmpty) {
              dueDate = DateTime.tryParse(dueDateController.text);
            }

            bloc.add(
              CreateTaskEvent(
                task: Tasks(
                  id: taskid,
                  title: titleController.text,
                  description: descriptionController.text,
                  status: statusController.text.isEmpty
                      ? 'pending'
                      : statusController.text,
                  priority: priorityController.text,
                  dueDate: dueDate!,
                  createdBy: '',
                  assignedTo: assigndToController.text,
                  createdAt: null,
                  updatedAt: null,
                  completedAt: null,
                ),
              ),
            );
          },
          child: const Text('add'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TaskBloc(),
      child: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(title: const Text('Create / Edit Task')),
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: taskid == null
                    ? form(context)
                    : FutureBuilder<Map<String, dynamic>?>(
                        future: loadTask(taskid!),
                        builder: (context, snap) {
                          if (snap.connectionState != ConnectionState.done) {
                            return const CircularProgressIndicator();
                          }
                          if (snap.hasError) {
                            return Text('Error loading task: ${snap.error}');
                          }
                          fillControllersOnce(snap.data);
                          return form(context);
                        },
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
