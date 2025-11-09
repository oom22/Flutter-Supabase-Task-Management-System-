import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:task_manager_project/core/models/profile/profile_model.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/features/task/bloc/task_bloc.dart';

class CreateEditTask extends StatelessWidget {
  final String? taskid;

  const CreateEditTask({this.taskid, super.key});

  Future<Map<String, dynamic>?> loadTask(String id) async {
    final supabaseIntegration = GetIt.I<SupabaseIntegration>();
    try {
      final response = await supabaseIntegration.fetchTaskById(id);
      return response;
    } catch (e) {
      return null;
    }
  }

  Future<void> pickDate(BuildContext context, TaskBloc bloc) async {
    final results = await showCalendarDatePicker2Dialog(
      context: context,
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.single,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 3650)),
        okButton: const Text('Ok'),
        cancelButton: const Text('Cancel'),
      ),
      dialogSize: const Size(325, 400),
    );

    if (results != null && results.isNotEmpty && results.first != null) {
      final picked = results.first!;
      bloc.add(UpdateCreateTaskFormEvent(dueDate: picked));
    }
  }

  void submitTask(
    BuildContext context,
    TaskBloc bloc,
    String? taskid,
    String title,
    String description,
    String priority,
    String? employeeId,
    DateTime? dueDate,
  ) {
    if (title.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter task title'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (employeeId == null || employeeId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an employee'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a due date'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final supabaseIntegration = GetIt.I<SupabaseIntegration>();
    final currentUserId = supabaseIntegration.getCurrentUserId();
    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User not authenticated'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    bloc.add(
      CreateTaskEvent(
        task: Tasks(
          id: taskid != null && taskid.isNotEmpty ? taskid : null,
          title: title.trim(),
          description: description.trim(),
          status: 'pending',
          priority: priority,
          dueDate: dueDate,
          createdBy: currentUserId,
          assignedTo: employeeId,
          createdAt: null,
          updatedAt: null,
          completedAt: null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final supabaseIntegration = GetIt.I<SupabaseIntegration>();
    final List<String> priorityOptions = ['low', 'medium', 'high', 'urgent'];
    final employeesFuture = supabaseIntegration.fetchAllEmployees();

    return BlocProvider(
      create: (context) => TaskBloc(),
      child: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is SuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Task Update successfully'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop(true);
          } else if (state is ErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.msg}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: taskid != null
            ? _EditTaskContent(
                taskid: taskid!,
                loadTask: loadTask,
                pickDate: pickDate,
                submitTask: submitTask,
                priorityOptions: priorityOptions,
                employeesFuture: employeesFuture,
              )
            : _CreateTaskContent(
                pickDate: pickDate,
                submitTask: submitTask,
                priorityOptions: priorityOptions,
                employeesFuture: employeesFuture,
              ),
      ),
    );
  }
}

class _EditTaskContent extends StatelessWidget {
  final String taskid;
  final Future<Map<String, dynamic>?> Function(String) loadTask;
  final Future<void> Function(BuildContext, TaskBloc) pickDate;
  final void Function(
    BuildContext,
    TaskBloc,
    String?,
    String,
    String,
    String,
    String?,
    DateTime?,
  )
  submitTask;
  final List<String> priorityOptions;
  final Future<List<Profile>> employeesFuture;

  const _EditTaskContent({
    required this.taskid,
    required this.loadTask,
    required this.pickDate,
    required this.submitTask,
    required this.priorityOptions,
    required this.employeesFuture,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TaskBloc>();

    return FutureBuilder<Map<String, dynamic>?>(
      future: loadTask(taskid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: AppColor.primary1,
            appBar: AppBar(
              backgroundColor: AppColor.primary1,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColor.primary2),
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: const Text(
                'Edit Task',
                style: TextStyle(
                  color: AppColor.primary2,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Scaffold(
            backgroundColor: AppColor.primary1,
            appBar: AppBar(
              backgroundColor: AppColor.primary1,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColor.primary2),
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: const Text(
                'Edit Task',
                style: TextStyle(
                  color: AppColor.primary2,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            body: Center(
              child: Text(
                'Error loading task: ${snapshot.error}',
                style: const TextStyle(color: AppColor.primary6),
              ),
            ),
          );
        }

        final taskData = snapshot.data!;
        final title = taskData['title']?.toString() ?? '';
        final description = taskData['description']?.toString() ?? '';
        final priority = taskData['priority']?.toString() ?? 'medium';
        final employeeId = taskData['assigned_to']?.toString();

        DateTime? dueDate;
        final due = taskData['due_date'];
        if (due != null) {
          dueDate = due is DateTime ? due : DateTime.tryParse(due.toString());
        }

        bloc.titleController.text = title;
        bloc.descriptionController.text = description;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          bloc.add(
            UpdateCreateTaskFormEvent(
              title: title,
              description: description,
              priority: priority,
              employeeId: employeeId,
              dueDate: dueDate,
            ),
          );
        });

        return BlocBuilder<TaskBloc, TaskState>(
          buildWhen: (previous, current) {
            if (current is CreateTaskFormState ||
                current is LoadingTaskState ||
                current is SuccessState ||
                current is ErrorState) {
              return true;
            }
            return false;
          },
          builder: (context, state) {
            final isLoading = state is LoadingTaskState;
            CreateTaskFormState formState;
            if (state is CreateTaskFormState) {
              formState = state;
            } else {
              formState = CreateTaskFormState(
                title: title,
                description: description,
                priority: priority,
                employeeId: employeeId,
                dueDate: dueDate,
              );
            }

            return Scaffold(
              backgroundColor: AppColor.primary1,
              appBar: AppBar(
                backgroundColor: AppColor.primary1,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColor.primary2),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                title: const Text(
                  'Edit Task',
                  style: TextStyle(
                    color: AppColor.primary2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: bloc.titleController,
                      decoration: InputDecoration(
                        labelText: 'Title',
                        prefixIcon: const Icon(
                          Icons.title,
                          color: AppColor.primary2,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: AppColor.primary3,
                      ),
                      onChanged: (value) {
                        bloc.add(UpdateCreateTaskFormEvent(title: value));
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: bloc.descriptionController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        prefixIcon: const Icon(
                          Icons.description,
                          color: AppColor.primary2,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: AppColor.primary3,
                      ),
                      onChanged: (value) {
                        bloc.add(UpdateCreateTaskFormEvent(description: value));
                      },
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: formState.priority.isEmpty
                          ? 'medium'
                          : formState.priority,
                      decoration: InputDecoration(
                        labelText: 'Priority',
                        prefixIcon: const Icon(
                          Icons.priority_high,
                          color: AppColor.primary2,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: AppColor.primary3,
                      ),
                      items: priorityOptions.map((priority) {
                        return DropdownMenuItem(
                          value: priority,
                          child: Text(priority),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          bloc.add(UpdateCreateTaskFormEvent(priority: value));
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => pickDate(context, bloc),
                      child: AbsorbPointer(
                        child: TextFormField(
                          key: ValueKey('date_${formState.dueDate ?? dueDate}'),
                          controller: TextEditingController(
                            text: (formState.dueDate ?? dueDate) != null
                                ? (formState.dueDate ?? dueDate)!
                                      .toIso8601String()
                                      .split('T')
                                      .first
                                : '',
                          ),
                          decoration: InputDecoration(
                            labelText: 'Due Date',
                            hintText: 'YYYY-MM-DD',
                            prefixIcon: const Icon(
                              Icons.calendar_today,
                              color: AppColor.primary2,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: AppColor.primary3,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FutureBuilder<List<Profile>>(
                      future: employeesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (snapshot.hasError ||
                            !snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return Text(
                            snapshot.hasError
                                ? 'Error loading employees'
                                : 'No employees available',
                            style: const TextStyle(color: AppColor.primary6),
                          );
                        }

                        return DropdownButtonFormField<String>(
                          value: formState.employeeId ?? employeeId,
                          decoration: InputDecoration(
                            labelText: 'Assign To',
                            prefixIcon: const Icon(
                              Icons.person,
                              color: AppColor.primary2,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: AppColor.primary3,
                          ),
                          items: snapshot.data!.map((employee) {
                            return DropdownMenuItem(
                              value: employee.id,
                              child: Text(employee.fullName),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              bloc.add(
                                UpdateCreateTaskFormEvent(employeeId: value),
                              );
                            }
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () => submitTask(
                                context,
                                bloc,
                                taskid,
                                bloc.titleController.text,
                                bloc.descriptionController.text,
                                formState.priority.isNotEmpty
                                    ? formState.priority
                                    : priority,
                                formState.employeeId ?? employeeId ?? '',
                                formState.dueDate ?? dueDate,
                              ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primary5,
                          padding: const EdgeInsets.all(15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColor.primary3,
                                ),
                              )
                            : const Text(
                                'Update Task',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColor.primary3,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _CreateTaskContent extends StatelessWidget {
  final Future<void> Function(BuildContext, TaskBloc) pickDate;
  final void Function(
    BuildContext,
    TaskBloc,
    String?,
    String,
    String,
    String,
    String?,
    DateTime?,
  )
  submitTask;
  final List<String> priorityOptions;
  final Future<List<Profile>> employeesFuture;

  const _CreateTaskContent({
    required this.pickDate,
    required this.submitTask,
    required this.priorityOptions,
    required this.employeesFuture,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        final isLoading = state is LoadingTaskState;
        final formState = state is CreateTaskFormState
            ? state
            : CreateTaskFormState();
        final bloc = context.read<TaskBloc>();

        return Scaffold(
          backgroundColor: AppColor.primary1,
          appBar: AppBar(
            backgroundColor: AppColor.primary1,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColor.primary2),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text(
              'Create Task',
              style: TextStyle(
                color: AppColor.primary2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: bloc.titleController,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    prefixIcon: const Icon(
                      Icons.title,
                      color: AppColor.primary2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColor.primary3,
                  ),
                  onChanged: (value) {
                    bloc.add(UpdateCreateTaskFormEvent(title: value));
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: bloc.descriptionController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    prefixIcon: const Icon(
                      Icons.description,
                      color: AppColor.primary2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColor.primary3,
                  ),
                  onChanged: (value) {
                    bloc.add(UpdateCreateTaskFormEvent(description: value));
                  },
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: formState.priority.isEmpty
                      ? 'medium'
                      : formState.priority,
                  decoration: InputDecoration(
                    labelText: 'Priority',
                    prefixIcon: const Icon(
                      Icons.priority_high,
                      color: AppColor.primary2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColor.primary3,
                  ),
                  items: priorityOptions.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Text(priority),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      bloc.add(UpdateCreateTaskFormEvent(priority: value));
                    }
                  },
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () => pickDate(context, bloc),
                  child: AbsorbPointer(
                    child: TextFormField(
                      key: ValueKey('date_${formState.dueDate}'),
                      controller: TextEditingController(
                        text: formState.dueDate != null
                            ? formState.dueDate!
                                  .toIso8601String()
                                  .split('T')
                                  .first
                            : '',
                      ),
                      decoration: InputDecoration(
                        labelText: 'Due Date',
                        hintText: 'YYYY-MM-DD',
                        prefixIcon: const Icon(
                          Icons.calendar_today,
                          color: AppColor.primary2,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: AppColor.primary3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FutureBuilder<List<Profile>>(
                  future: employeesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError ||
                        !snapshot.hasData ||
                        snapshot.data!.isEmpty) {
                      return Text(
                        snapshot.hasError
                            ? 'Error loading employees'
                            : 'No employees available',
                        style: const TextStyle(color: AppColor.primary6),
                      );
                    }

                    return DropdownButtonFormField<String>(
                      value: formState.employeeId,
                      decoration: InputDecoration(
                        labelText: 'Assign To',
                        prefixIcon: const Icon(
                          Icons.person,
                          color: AppColor.primary2,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: AppColor.primary3,
                      ),
                      items: snapshot.data!.map((employee) {
                        return DropdownMenuItem(
                          value: employee.id,
                          child: Text(employee.fullName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          bloc.add(
                            UpdateCreateTaskFormEvent(employeeId: value),
                          );
                        }
                      },
                    );
                  },
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () => submitTask(
                            context,
                            bloc,
                            null,
                            bloc.titleController.text,
                            bloc.descriptionController.text,
                            formState.priority,
                            formState.employeeId,
                            formState.dueDate,
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary5,
                      padding: const EdgeInsets.all(15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColor.primary3,
                            ),
                          )
                        : const Text(
                            'Create Task',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColor.primary3,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
