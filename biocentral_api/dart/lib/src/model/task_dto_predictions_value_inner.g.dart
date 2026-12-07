// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_dto_predictions_value_inner.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TaskDTOPredictionsValueInnerKindEnum
    _$taskDTOPredictionsValueInnerKindEnum_mutation =
    const TaskDTOPredictionsValueInnerKindEnum._('mutation');

TaskDTOPredictionsValueInnerKindEnum
    _$taskDTOPredictionsValueInnerKindEnumValueOf(String name) {
  switch (name) {
    case 'mutation':
      return _$taskDTOPredictionsValueInnerKindEnum_mutation;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TaskDTOPredictionsValueInnerKindEnum>
    _$taskDTOPredictionsValueInnerKindEnumValues = BuiltSet<
        TaskDTOPredictionsValueInnerKindEnum>(const <TaskDTOPredictionsValueInnerKindEnum>[
  _$taskDTOPredictionsValueInnerKindEnum_mutation,
]);

Serializer<TaskDTOPredictionsValueInnerKindEnum>
    _$taskDTOPredictionsValueInnerKindEnumSerializer =
    _$TaskDTOPredictionsValueInnerKindEnumSerializer();

class _$TaskDTOPredictionsValueInnerKindEnumSerializer
    implements PrimitiveSerializer<TaskDTOPredictionsValueInnerKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'mutation': 'mutation',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'mutation': 'mutation',
  };

  @override
  final Iterable<Type> types = const <Type>[
    TaskDTOPredictionsValueInnerKindEnum
  ];
  @override
  final String wireName = 'TaskDTOPredictionsValueInnerKindEnum';

  @override
  Object serialize(
          Serializers serializers, TaskDTOPredictionsValueInnerKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TaskDTOPredictionsValueInnerKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TaskDTOPredictionsValueInnerKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TaskDTOPredictionsValueInner extends TaskDTOPredictionsValueInner {
  @override
  final OneOf oneOf;

  factory _$TaskDTOPredictionsValueInner(
          [void Function(TaskDTOPredictionsValueInnerBuilder)? updates]) =>
      (TaskDTOPredictionsValueInnerBuilder()..update(updates))._build();

  _$TaskDTOPredictionsValueInner._({required this.oneOf}) : super._();
  @override
  TaskDTOPredictionsValueInner rebuild(
          void Function(TaskDTOPredictionsValueInnerBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TaskDTOPredictionsValueInnerBuilder toBuilder() =>
      TaskDTOPredictionsValueInnerBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TaskDTOPredictionsValueInner && oneOf == other.oneOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, oneOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TaskDTOPredictionsValueInner')
          ..add('oneOf', oneOf))
        .toString();
  }
}

class TaskDTOPredictionsValueInnerBuilder
    implements
        Builder<TaskDTOPredictionsValueInner,
            TaskDTOPredictionsValueInnerBuilder> {
  _$TaskDTOPredictionsValueInner? _$v;

  OneOf? _oneOf;
  OneOf? get oneOf => _$this._oneOf;
  set oneOf(OneOf? oneOf) => _$this._oneOf = oneOf;

  TaskDTOPredictionsValueInnerBuilder() {
    TaskDTOPredictionsValueInner._defaults(this);
  }

  TaskDTOPredictionsValueInnerBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _oneOf = $v.oneOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TaskDTOPredictionsValueInner other) {
    _$v = other as _$TaskDTOPredictionsValueInner;
  }

  @override
  void update(void Function(TaskDTOPredictionsValueInnerBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TaskDTOPredictionsValueInner build() => _build();

  _$TaskDTOPredictionsValueInner _build() {
    final _$result = _$v ??
        _$TaskDTOPredictionsValueInner._(
          oneOf: BuiltValueNullFieldError.checkNotNull(
              oneOf, r'TaskDTOPredictionsValueInner', 'oneOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
