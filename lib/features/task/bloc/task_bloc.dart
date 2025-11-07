import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc() : super(TaskInitial()) {
    on<CreateTaskEvent>((event, emit) async {
      try {
        await Supabase.instance.client.from('tasks').insert({
          'title': event.task.title,
          'description': event.task.description,
          'priority': event.task.priority,
          'due_date': event.task.dueDate.toIso8601String(),
          'created_by': Supabase.instance.client.auth.currentUser!.id,
          'assigned_to': event.task.assignedTo,
          'updated_at': null,
          'completed_at': null,
        });
      } catch (e) {
        print('AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA');
        print('ido');
        print(e);
      }
    });
    on<DeleteTaskEvent>((event, emit) {});
    on<EditTaskEvent>((event, emit) {});
  }
}
