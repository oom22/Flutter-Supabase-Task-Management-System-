// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'tasks_model.dart';

class TasksMapper extends ClassMapperBase<Tasks> {
  TasksMapper._();

  static TasksMapper? _instance;
  static TasksMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TasksMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'Tasks';

  static String? _$id(Tasks v) => v.id;
  static const Field<Tasks, String?> _f$id = Field('id', _$id);
  static String _$title(Tasks v) => v.title;
  static const Field<Tasks, String> _f$title = Field('title', _$title);
  static String? _$description(Tasks v) => v.description;
  static const Field<Tasks, String> _f$description = Field(
    'description',
    _$description,
  );
  static String? _$status(Tasks v) => v.status;
  static const Field<Tasks, String> _f$status = Field('status', _$status);
  static String? _$priority(Tasks v) => v.priority;
  static const Field<Tasks, String> _f$priority = Field('priority', _$priority);
  static DateTime _$dueDate(Tasks v) => v.dueDate;
  static const Field<Tasks, DateTime> _f$dueDate = Field(
    'dueDate',
    _$dueDate,
    key: r'due_date',
  );
  static String _$createdBy(Tasks v) => v.createdBy;
  static const Field<Tasks, String> _f$createdBy = Field(
    'createdBy',
    _$createdBy,
    key: r'created_by',
  );
  static String _$assignedTo(Tasks v) => v.assignedTo;
  static const Field<Tasks, String> _f$assignedTo = Field(
    'assignedTo',
    _$assignedTo,
    key: r'assigned_to',
  );
  static DateTime? _$createdAt(Tasks v) => v.createdAt;
  static const Field<Tasks, DateTime> _f$createdAt = Field(
    'createdAt',
    _$createdAt,
    key: r'created_at',
  );
  static DateTime? _$updatedAt(Tasks v) => v.updatedAt;
  static const Field<Tasks, DateTime> _f$updatedAt = Field(
    'updatedAt',
    _$updatedAt,
    key: r'updated_at',
  );
  static DateTime? _$completedAt(Tasks v) => v.completedAt;
  static const Field<Tasks, DateTime> _f$completedAt = Field(
    'completedAt',
    _$completedAt,
    key: r'completed_at',
  );

  @override
  final MappableFields<Tasks> fields = const {
    #id: _f$id,
    #title: _f$title,
    #description: _f$description,
    #status: _f$status,
    #priority: _f$priority,
    #dueDate: _f$dueDate,
    #createdBy: _f$createdBy,
    #assignedTo: _f$assignedTo,
    #createdAt: _f$createdAt,
    #updatedAt: _f$updatedAt,
    #completedAt: _f$completedAt,
  };

  static Tasks _instantiate(DecodingData data) {
    return Tasks(
      id: data.dec(_f$id),
      title: data.dec(_f$title),
      description: data.dec(_f$description),
      status: data.dec(_f$status),
      priority: data.dec(_f$priority),
      dueDate: data.dec(_f$dueDate),
      createdBy: data.dec(_f$createdBy),
      assignedTo: data.dec(_f$assignedTo),
      createdAt: data.dec(_f$createdAt),
      updatedAt: data.dec(_f$updatedAt),
      completedAt: data.dec(_f$completedAt),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static Tasks fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<Tasks>(map);
  }

  static Tasks fromJson(String json) {
    return ensureInitialized().decodeJson<Tasks>(json);
  }
}

mixin TasksMappable {
  String toJson() {
    return TasksMapper.ensureInitialized().encodeJson<Tasks>(this as Tasks);
  }

  Map<String, dynamic> toMap() {
    return TasksMapper.ensureInitialized().encodeMap<Tasks>(this as Tasks);
  }

  TasksCopyWith<Tasks, Tasks, Tasks> get copyWith =>
      _TasksCopyWithImpl<Tasks, Tasks>(this as Tasks, $identity, $identity);
  @override
  String toString() {
    return TasksMapper.ensureInitialized().stringifyValue(this as Tasks);
  }

  @override
  bool operator ==(Object other) {
    return TasksMapper.ensureInitialized().equalsValue(this as Tasks, other);
  }

  @override
  int get hashCode {
    return TasksMapper.ensureInitialized().hashValue(this as Tasks);
  }
}

extension TasksValueCopy<$R, $Out> on ObjectCopyWith<$R, Tasks, $Out> {
  TasksCopyWith<$R, Tasks, $Out> get $asTasks =>
      $base.as((v, t, t2) => _TasksCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TasksCopyWith<$R, $In extends Tasks, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    String? title,
    String? description,
    String? status,
    String? priority,
    DateTime? dueDate,
    String? createdBy,
    String? assignedTo,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
  });
  TasksCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _TasksCopyWithImpl<$R, $Out> extends ClassCopyWithBase<$R, Tasks, $Out>
    implements TasksCopyWith<$R, Tasks, $Out> {
  _TasksCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<Tasks> $mapper = TasksMapper.ensureInitialized();
  @override
  $R call({
    Object? id = $none,
    String? title,
    Object? description = $none,
    Object? status = $none,
    Object? priority = $none,
    DateTime? dueDate,
    String? createdBy,
    String? assignedTo,
    Object? createdAt = $none,
    Object? updatedAt = $none,
    Object? completedAt = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != $none) #id: id,
      if (title != null) #title: title,
      if (description != $none) #description: description,
      if (status != $none) #status: status,
      if (priority != $none) #priority: priority,
      if (dueDate != null) #dueDate: dueDate,
      if (createdBy != null) #createdBy: createdBy,
      if (assignedTo != null) #assignedTo: assignedTo,
      if (createdAt != $none) #createdAt: createdAt,
      if (updatedAt != $none) #updatedAt: updatedAt,
      if (completedAt != $none) #completedAt: completedAt,
    }),
  );
  @override
  Tasks $make(CopyWithData data) => Tasks(
    id: data.get(#id, or: $value.id),
    title: data.get(#title, or: $value.title),
    description: data.get(#description, or: $value.description),
    status: data.get(#status, or: $value.status),
    priority: data.get(#priority, or: $value.priority),
    dueDate: data.get(#dueDate, or: $value.dueDate),
    createdBy: data.get(#createdBy, or: $value.createdBy),
    assignedTo: data.get(#assignedTo, or: $value.assignedTo),
    createdAt: data.get(#createdAt, or: $value.createdAt),
    updatedAt: data.get(#updatedAt, or: $value.updatedAt),
    completedAt: data.get(#completedAt, or: $value.completedAt),
  );

  @override
  TasksCopyWith<$R2, Tasks, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _TasksCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

