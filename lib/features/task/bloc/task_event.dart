part of 'task_bloc.dart';

@immutable
sealed class TaskEvent {}

class CreateTaskEvent extends TaskEvent {
  final Tasks task;

  CreateTaskEvent({required this.task});

}

class DeleteTaskEvent extends TaskEvent {}

class EditTaskEvent extends TaskEvent {}
