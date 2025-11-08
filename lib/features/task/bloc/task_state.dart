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

final class AddingCommentState extends TaskState {}
