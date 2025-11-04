// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'task_comment_model.dart';

class TasksCommentsMapper extends ClassMapperBase<TasksComments> {
  TasksCommentsMapper._();

  static TasksCommentsMapper? _instance;
  static TasksCommentsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TasksCommentsMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'TasksComments';

  static String _$id(TasksComments v) => v.id;
  static const Field<TasksComments, String> _f$id = Field('id', _$id);
  static String _$taskId(TasksComments v) => v.taskId;
  static const Field<TasksComments, String> _f$taskId = Field(
    'taskId',
    _$taskId,
    key: r'task_id',
  );
  static String _$userId(TasksComments v) => v.userId;
  static const Field<TasksComments, String> _f$userId = Field(
    'userId',
    _$userId,
    key: r'user_id',
  );
  static String? _$comment(TasksComments v) => v.comment;
  static const Field<TasksComments, String> _f$comment = Field(
    'comment',
    _$comment,
  );
  static DateTime? _$createdAt(TasksComments v) => v.createdAt;
  static const Field<TasksComments, DateTime> _f$createdAt = Field(
    'createdAt',
    _$createdAt,
    key: r'created_at',
  );

  @override
  final MappableFields<TasksComments> fields = const {
    #id: _f$id,
    #taskId: _f$taskId,
    #userId: _f$userId,
    #comment: _f$comment,
    #createdAt: _f$createdAt,
  };

  static TasksComments _instantiate(DecodingData data) {
    return TasksComments(
      id: data.dec(_f$id),
      taskId: data.dec(_f$taskId),
      userId: data.dec(_f$userId),
      comment: data.dec(_f$comment),
      createdAt: data.dec(_f$createdAt),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static TasksComments fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TasksComments>(map);
  }

  static TasksComments fromJson(String json) {
    return ensureInitialized().decodeJson<TasksComments>(json);
  }
}

mixin TasksCommentsMappable {
  String toJson() {
    return TasksCommentsMapper.ensureInitialized().encodeJson<TasksComments>(
      this as TasksComments,
    );
  }

  Map<String, dynamic> toMap() {
    return TasksCommentsMapper.ensureInitialized().encodeMap<TasksComments>(
      this as TasksComments,
    );
  }

  TasksCommentsCopyWith<TasksComments, TasksComments, TasksComments>
  get copyWith => _TasksCommentsCopyWithImpl<TasksComments, TasksComments>(
    this as TasksComments,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return TasksCommentsMapper.ensureInitialized().stringifyValue(
      this as TasksComments,
    );
  }

  @override
  bool operator ==(Object other) {
    return TasksCommentsMapper.ensureInitialized().equalsValue(
      this as TasksComments,
      other,
    );
  }

  @override
  int get hashCode {
    return TasksCommentsMapper.ensureInitialized().hashValue(
      this as TasksComments,
    );
  }
}

extension TasksCommentsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, TasksComments, $Out> {
  TasksCommentsCopyWith<$R, TasksComments, $Out> get $asTasksComments =>
      $base.as((v, t, t2) => _TasksCommentsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TasksCommentsCopyWith<$R, $In extends TasksComments, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    String? taskId,
    String? userId,
    String? comment,
    DateTime? createdAt,
  });
  TasksCommentsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _TasksCommentsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TasksComments, $Out>
    implements TasksCommentsCopyWith<$R, TasksComments, $Out> {
  _TasksCommentsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TasksComments> $mapper =
      TasksCommentsMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    String? taskId,
    String? userId,
    Object? comment = $none,
    Object? createdAt = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (taskId != null) #taskId: taskId,
      if (userId != null) #userId: userId,
      if (comment != $none) #comment: comment,
      if (createdAt != $none) #createdAt: createdAt,
    }),
  );
  @override
  TasksComments $make(CopyWithData data) => TasksComments(
    id: data.get(#id, or: $value.id),
    taskId: data.get(#taskId, or: $value.taskId),
    userId: data.get(#userId, or: $value.userId),
    comment: data.get(#comment, or: $value.comment),
    createdAt: data.get(#createdAt, or: $value.createdAt),
  );

  @override
  TasksCommentsCopyWith<$R2, TasksComments, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TasksCommentsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

