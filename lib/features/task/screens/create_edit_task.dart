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

  final List<String> statusOptions = ['pending', 'in_progress', 'completed'];
  final List<String> priorityOptions = ['low', 'medium', 'high', 'urgent'];
  CreateEditTask({super.key});

  Future<void> _pickDate(BuildContext context) async {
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
      // Save as YYYY-MM-DD (ISO date part)
      dueDateController.text = picked.toIso8601String().split('T').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TaskBloc(),
      child: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          final bloc = context.read<TaskBloc>();
          return Scaffold(
            appBar: AppBar(title: const Text('Create / Edit Task')),
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CustomField(
                      hint: "title",
                      label: 'title',
                      controller: titleController,
                    ),
                    CustomField(
                      hint: "description",
                      label: 'description',
                      controller: descriptionController,
                    ),

                    // PRIORITY as a dropdown linked to priorityController
                    DropdownMenu<String>(
                      label: const Text('priority'),
                      initialSelection: priorityController.text.isEmpty
                          ? null
                          : priorityController.text,
                      dropdownMenuEntries: priorityOptions
                          .map(
                            (s) => DropdownMenuEntry<String>(
                              value: s,
                              label: s.replaceAll('_', ' '),
                            ),
                          )
                          .toList(),
                      onSelected: (value) {
                        priorityController.text = value ?? '';
                      },
                    ),

                    // Tap to open date picker
                    GestureDetector(
                      onTap: () async {
                        FocusScope.of(context).unfocus();
                        await _pickDate(context);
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

                    // Employees dropdown (selects profiles with role='employee')
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: Supabase.instance.client
                          .from('profiles')
                          .select()
                          .eq('role', 'employee'),
                      builder: (context, snap) {
                        if (snap.connectionState != ConnectionState.done) {
                          return const DropdownMenu<String>(
                            dropdownMenuEntries: [],
                          );
                        }

                        if (snap.hasError) {
                          return Text('Error: ${snap.error}');
                        }

                        final rows =
                            snap.data ?? const <Map<String, dynamic>>[];
                        final entries = rows.map((r) {
                          final id = (r['id'] ?? '').toString();
                          final label = (r['full_name'] ?? r['email'] ?? id)
                              .toString();
                          return DropdownMenuEntry<String>(
                            value: id,
                            label: label,
                          );
                        }).toList();

                        return DropdownMenu<String>(
                          dropdownMenuEntries: entries,
                          onSelected: (value) =>
                              assigndToController.text = value ?? '',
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
                              id: '',
                              title: titleController.text.trim(),
                              description: descriptionController.text.trim(),
                              status: statusController.text.trim().isEmpty
                                  ? 'pending'
                                  : statusController.text.trim(),
                              priority: priorityController.text.trim(),
                              dueDate:
                                  dueDate!, // nullable in your model? if so, remove !
                              createdBy: '',
                              assignedTo: assigndToController.text.trim(),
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
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
