import 'package:bloc/bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:meta/meta.dart';
import 'package:task_manager_project/core/models/task_comment/task_comment_model.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final SupabaseIntegration supabaseIntegration = GetIt.I<SupabaseIntegration>();

  Map<String, List<Tasks>> groupTasksByStatus(List<Tasks> tasks) {
    final grouped = <String, List<Tasks>>{
      'Pending': [],
      'In-progress': [],
      'Completed': [],
    };

    for (var task in tasks) {
      final status = task.status ?? 'pending';
      if (status == 'pending') {
        grouped['Pending']!.add(task);
      } else if (status == 'in_progress') {
        grouped['In-progress']!.add(task);
      } else if (status == 'completed') {
        grouped['Completed']!.add(task);
      } else {
        grouped['Pending']!.add(task);
      }
    }

    return grouped;
  }

  TaskBloc() : super(TaskInitial()) {
    on<CreateTaskEvent>((event, emit) async {
      try {
        final currentUserId = supabaseIntegration.getCurrentUserId();
        if (currentUserId == null) {
          emit(ErrorState(msg: 'User not authenticated'));
          return;
        }

        await supabaseIntegration.createTask(
          title: event.task.title,
          description: event.task.description,
          priority: event.task.priority,
          dueDate: event.task.dueDate.toIso8601String(),
          createdBy: currentUserId,
          assignedTo: event.task.assignedTo,
        );
        emit(SuccessState());
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });

    on<FetchEmployeeTasksEvent>((event, emit) async {
      try {
        emit(LoadingTaskState());

        final currentUserId = supabaseIntegration.getCurrentUserId();
        if (currentUserId == null) {
          emit(ErrorState(msg: 'User not authenticated'));
          return;
        }

        final response = await supabaseIntegration.fetchEmployeeTasks(currentUserId);

        final tasksList = response
            .map((item) => TasksMapper.fromMap(item))
            .toList();

        emit(TasksLoadedState(tasks: tasksList));
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });

    on<DeleteTaskEvent>((event, emit) {});
    on<EditTaskEvent>((event, emit) {});

    on<AddCommentEvent>((event, emit) async {
      try {
        emit(AddingCommentState());
        final currentUserId = supabaseIntegration.getCurrentUserId();
        if (currentUserId == null) {
          emit(ErrorState(msg: 'User not authenticated'));
          return;
        }

        await supabaseIntegration.addComment(
          taskId: event.taskId,
          comment: event.comment,
        );
        
        final commentsResponse = await supabaseIntegration.fetchTaskComments(event.taskId);
        final commentsList = commentsResponse
            .map((item) => TasksCommentsMapper.fromMap(item))
            .toList();
        
        emit(CommentsLoadedState(comments: commentsList));
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });

    on<FetchTaskCommentsEvent>((event, emit) async {
      try {
        emit(LoadingTaskState());
        final response = await supabaseIntegration.fetchTaskComments(event.taskId);
        final commentsList = response
            .map((item) => TasksCommentsMapper.fromMap(item))
            .toList();
        emit(CommentsLoadedState(comments: commentsList));
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });

    on<UpdateTaskStatusEvent>((event, emit) async {
      try {
        emit(LoadingTaskState());
        await supabaseIntegration.updateTaskStatus(
          taskId: event.taskId,
          status: event.status,
        );
        emit(SuccessState());
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });
  }
}
