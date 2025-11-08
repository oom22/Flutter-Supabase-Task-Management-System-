part of 'task_bloc.dart';

@immutable
sealed class TaskState {}

final class TaskInitial extends TaskState {}

final class LoadingTaskState extends TaskState {}

final class TasksLoadedState extends TaskState {
  final List<Tasks> tasks;

  TasksLoadedState({required this.tasks});
}

final class ErrorState extends TaskState {
  final String msg;

  ErrorState({required this.msg});
}

final class SuccessState extends TaskState {}

final class TaskDeletedState extends TaskState {}

final class TaskStatusUpdatedState extends TaskState {
  final String newStatus;

  TaskStatusUpdatedState({required this.newStatus});
}

final class AddingCommentState extends TaskState {}

final class CommentsLoadedState extends TaskState {
  final List<TasksComments> comments;

  CommentsLoadedState({required this.comments});
}

final class CreateTaskFormState extends TaskState {
  final String title;
  final String description;
  final String priority;
  final String? employeeId;
  final DateTime? dueDate;

  CreateTaskFormState({
    this.title = '',
    this.description = '',
    this.priority = 'medium',
    this.employeeId,
    this.dueDate,
  });
}
