import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  List<String> statusOptions = ['pending', 'in_progress', 'completed'];

  CreateEditTask({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TaskBloc(),
      child: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          final bloc = context.read<TaskBloc>();
          return Scaffold(
            body: Center(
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

                  // CustomField(
                  //   hint: "status",
                  //   label: 'status',
                  //   controller: statusController,
                  // ),
                  // DropdownMenu(
                  //   dropdownMenuEntries:
                  //       statusOptions as List<DropdownMenuEntry<dynamic>>,
                  // ),
                  CustomField(
                    hint: "priority",
                    label: 'priority',
                    controller: priorityController,
                  ),

                  CustomField(hint: "due date", label: 'due date'),
                  // created by will be the user -----------------
                  CustomField(hint: "assgined to ", label: 'assigned to'),

                  // updated at will be taken if the action was an edit action
                  // also completed
                  ElevatedButton(
                    onPressed: () {
                      bloc.add(
                        CreateTaskEvent(
                          task: Tasks(
                            id: '',
                            title: titleController.text,
                            description: descriptionController.text,
                            status: statusController.text,
                            priority: priorityController.text,
                            dueDate: DateTime(DateTime.monday),
                            createdBy: '',
                            assignedTo: '',
                            createdAt: null,
                            updatedAt: null,
                            completedAt: null,
                          ),
                        ),
                      );
                    },
                    child: Text('add'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
