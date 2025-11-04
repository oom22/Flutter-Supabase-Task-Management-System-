part of 'task_bloc.dart';

@immutable
sealed class TaskEvent {}

class CreateTaskEvent extends TaskEvent {}

class DeleteTaskEvent extends TaskEvent {}

class EditTaskEvent extends TaskEvent {}
