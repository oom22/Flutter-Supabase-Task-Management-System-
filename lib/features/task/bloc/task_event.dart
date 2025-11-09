part of 'task_bloc.dart';

@immutable
sealed class TaskEvent {}

class CreateTaskEvent extends TaskEvent {
  final Tasks task;

  CreateTaskEvent({required this.task});
}

class FetchEmployeeTasksEvent extends TaskEvent {}

class FetchManagerTasksEvent extends TaskEvent {}

class DeleteTaskEvent extends TaskEvent {
  final String taskId;

  DeleteTaskEvent({required this.taskId});
}

class EditTaskEvent extends TaskEvent {}

class AddCommentEvent extends TaskEvent {
  final String taskId;
  final String comment;

  AddCommentEvent({
    required this.taskId,
    required this.comment,
  });
}

class UpdateTaskStatusEvent extends TaskEvent {
  final String taskId;
  final String status;

  UpdateTaskStatusEvent({
    required this.taskId,
    required this.status,
  });
}

class FetchTaskCommentsEvent extends TaskEvent {
  final String taskId;

  FetchTaskCommentsEvent({required this.taskId});
}

class UpdateCreateTaskFormEvent extends TaskEvent {
  final String? title;
  final String? description;
  final String? priority;
  final String? employeeId;
  final DateTime? dueDate;

  UpdateCreateTaskFormEvent({
    this.title,
    this.description,
    this.priority,
    this.employeeId,
    this.dueDate,
  });
}

class StartStreamEmployeeTasksEvent extends TaskEvent {}

class StartStreamManagerTasksEvent extends TaskEvent {}

class StopStreamEvent extends TaskEvent {}

class UpdateTasksFromStreamEvent extends TaskEvent {
  final List<Tasks> tasks;
  UpdateTasksFromStreamEvent({required this.tasks});
}

class ErrorFromStreamEvent extends TaskEvent {
  final String error;
  ErrorFromStreamEvent({required this.error});
}

class StartStreamTaskCommentsEvent extends TaskEvent {
  final String taskId;
  StartStreamTaskCommentsEvent({required this.taskId});
}

class StopStreamCommentsEvent extends TaskEvent {}

class UpdateCommentsFromStreamEvent extends TaskEvent {
  final List<TasksComments> comments;
  UpdateCommentsFromStreamEvent({required this.comments});
}
