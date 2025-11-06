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
          'id': '926a22d6-cbaf-462c-bf43-a0021b4bce59',
          'title': event.task.title,
          'description': event.task.description,
          'priority': event.task.priority,
          'due_date': DateTime.now().toString(),
          'created_by': "926a22d6-cbaf-462c-bf43-a0021b4bce59",
          'assigned_to': "926a22d6-cbaf-462c-bf43-a0021b4bce59",
          'created_at': DateTime.now().toString(),
          'updated_at': null,
          'completed_at': null,
        });
        print('a');
      } catch (e) {
        print(e);
      }
    });
    on<DeleteTaskEvent>((event, emit) {});
    on<EditTaskEvent>((event, emit) {});
  }
}
