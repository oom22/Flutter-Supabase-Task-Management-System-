import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:meta/meta.dart';
import 'package:task_manager_project/core/models/task_comment/task_comment_model.dart';
import 'package:task_manager_project/core/models/tasks/tasks_model.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final SupabaseIntegration supabaseIntegration = GetIt.I<SupabaseIntegration>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  StreamSubscription<List<Map<String, dynamic>>>? _tasksStreamSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _commentsStreamSubscription;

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

  TaskBloc() : super(CreateTaskFormState()) {
    on<CreateTaskEvent>((event, emit) async {
      try {
        emit(LoadingTaskState());
        final currentUserId = supabaseIntegration.getCurrentUserId();
        if (currentUserId == null) {
          emit(ErrorState(msg: 'User not authenticated'));
          return;
        }

        if (event.task.id != null && event.task.id!.isNotEmpty) {
          await supabaseIntegration.updateTask(
            taskId: event.task.id!,
            title: event.task.title,
            description: event.task.description,
            priority: event.task.priority,
            dueDate: event.task.dueDate.toIso8601String(),
            assignedTo: event.task.assignedTo,
          );
        } else {
          await supabaseIntegration.createTask(
            title: event.task.title,
            description: event.task.description,
            priority: event.task.priority,
            dueDate: event.task.dueDate.toIso8601String(),
            createdBy: currentUserId,
            assignedTo: event.task.assignedTo,
          );
        }
        emit(SuccessState());
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });

    on<UpdateCreateTaskFormEvent>((event, emit) {
      CreateTaskFormState currentState;
      if (state is CreateTaskFormState) {
        currentState = state as CreateTaskFormState;
      } else {
        currentState = CreateTaskFormState();
      }
      
      emit(CreateTaskFormState(
        title: event.title ?? currentState.title,
        description: event.description ?? currentState.description,
        priority: event.priority ?? currentState.priority,
        employeeId: event.employeeId ?? currentState.employeeId,
        dueDate: event.dueDate ?? currentState.dueDate,
      ));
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

    on<FetchManagerTasksEvent>((event, emit) async {
      try {
        emit(LoadingTaskState());

        final currentUserId = supabaseIntegration.getCurrentUserId();
        if (currentUserId == null) {
          emit(ErrorState(msg: 'User not authenticated'));
          return;
        }

        final response = await supabaseIntegration.fetchManagerTasks(currentUserId);

        final tasksList = response
            .map((item) => TasksMapper.fromMap(item))
            .toList();

        emit(TasksLoadedState(tasks: tasksList));
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });

    on<DeleteTaskEvent>((event, emit) async {
      try {
        emit(LoadingTaskState());
        await supabaseIntegration.deleteTask(event.taskId);
        emit(TaskDeletedState());
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });
    on<EditTaskEvent>((event, emit) {});

    on<AddCommentEvent>((event, emit) async {
      try {
        final previousState = state;
        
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
        
      
        if (previousState is CommentsLoadedState || _commentsStreamSubscription != null) {
          try {
            final response = await supabaseIntegration.fetchTaskComments(event.taskId);
            final commentsList = response
                .map((item) => TasksCommentsMapper.fromMap(item))
                .toList();
            emit(CommentsLoadedState(comments: commentsList));
          } catch (e) {
            if (previousState is CommentsLoadedState) {
              emit(previousState);
            } else {
              emit(SuccessState());
            }
          }
        } else if (previousState is TasksLoadedState) {
          emit(previousState);
        } else {
          emit(SuccessState());
        }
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
        emit(TaskStatusUpdatedState(newStatus: event.status));
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });

    on<StartStreamEmployeeTasksEvent>((event, emit) async {
      final currentUserId = supabaseIntegration.getCurrentUserId();
      if (currentUserId == null) {
        emit(ErrorState(msg: 'User not authenticated'));
        return;
      }

      await _tasksStreamSubscription?.cancel();
      emit(LoadingTaskState());

      try {
        final initialData = await supabaseIntegration.fetchEmployeeTasks(currentUserId);
        final tasksList = initialData
            .map((item) => TasksMapper.fromMap(item))
            .toList();
        emit(TasksLoadedState(tasks: tasksList));

        _tasksStreamSubscription = supabaseIntegration
            .streamEmployeeTasks(currentUserId)
            .listen(
              (data) {
                try {
                  final updatedTasksList = data
                      .map((item) => TasksMapper.fromMap(item))
                      .toList();
                  add(UpdateTasksFromStreamEvent(tasks: updatedTasksList));
                } catch (e) {
                  add(ErrorFromStreamEvent(error: e.toString()));
                }
              },
              onError: (error) {
                add(ErrorFromStreamEvent(error: error.toString()));
              },
            );
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });

    on<StartStreamManagerTasksEvent>((event, emit) async {
      final currentUserId = supabaseIntegration.getCurrentUserId();
      if (currentUserId == null) {
        emit(ErrorState(msg: 'User not authenticated'));
        return;
      }

      await _tasksStreamSubscription?.cancel();
      emit(LoadingTaskState());

      try {
        final initialData = await supabaseIntegration.fetchManagerTasks(currentUserId);
        final tasksList = initialData
            .map((item) => TasksMapper.fromMap(item))
            .toList();
        emit(TasksLoadedState(tasks: tasksList));

        _tasksStreamSubscription = supabaseIntegration
            .streamManagerTasks(currentUserId)
            .listen(
              (data) {
                try {
                  final updatedTasksList = data
                      .map((item) => TasksMapper.fromMap(item))
                      .toList();
                  add(UpdateTasksFromStreamEvent(tasks: updatedTasksList));
                } catch (e) {
                  add(ErrorFromStreamEvent(error: e.toString()));
                }
              },
              onError: (error) {
                add(ErrorFromStreamEvent(error: error.toString()));
              },
            );
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });

    on<StopStreamEvent>((event, emit) async {
      await _tasksStreamSubscription?.cancel();
      _tasksStreamSubscription = null;
    });

    on<UpdateTasksFromStreamEvent>((event, emit) {
      emit(TasksLoadedState(tasks: event.tasks));
    });

    on<ErrorFromStreamEvent>((event, emit) {
      emit(ErrorState(msg: event.error));
    });

    on<StartStreamTaskCommentsEvent>((event, emit) async {
      await _commentsStreamSubscription?.cancel();

      try {
        final initialData = await supabaseIntegration.fetchTaskComments(event.taskId);
        final commentsList = initialData
            .map((item) => TasksCommentsMapper.fromMap(item))
            .toList();
        emit(CommentsLoadedState(comments: commentsList));

        _commentsStreamSubscription = supabaseIntegration
            .streamTaskComments(event.taskId)
            .listen(
              (data) {
                try {
                  final updatedCommentsList = data
                      .map((item) => TasksCommentsMapper.fromMap(item))
                      .toList();
                  add(UpdateCommentsFromStreamEvent(comments: updatedCommentsList));
                } catch (e) {
                  add(ErrorFromStreamEvent(error: e.toString()));
                }
              },
              onError: (error) {
                add(ErrorFromStreamEvent(error: error.toString()));
              },
            );
      } catch (e) {
        emit(ErrorState(msg: e.toString()));
      }
    });

    on<StopStreamCommentsEvent>((event, emit) async {
      await _commentsStreamSubscription?.cancel();
      _commentsStreamSubscription = null;
    });

    on<UpdateCommentsFromStreamEvent>((event, emit) {
      emit(CommentsLoadedState(comments: event.comments));
    });
  }

  @override
  Future<void> close() {
    _tasksStreamSubscription?.cancel();
    _commentsStreamSubscription?.cancel();
    titleController.dispose();
    descriptionController.dispose();
    return super.close();
  }
}
