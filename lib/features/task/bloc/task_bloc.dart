import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc() : super(TaskInitial()) {
    on<CreateTaskEvent>((event, emit) {

    });
        on<DeleteTaskEvent>((event, emit) {
    });
        on<EditTaskEvent>((event, emit) {
    });
  }
}
