// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_learning_evaluation_schedule.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ActiveLearningEvaluationSchedule _$NONE =
    const ActiveLearningEvaluationSchedule._('NONE');
const ActiveLearningEvaluationSchedule _$EVERY_ROUND =
    const ActiveLearningEvaluationSchedule._('EVERY_ROUND');
const ActiveLearningEvaluationSchedule _$FINAL =
    const ActiveLearningEvaluationSchedule._('FINAL');

ActiveLearningEvaluationSchedule _$valueOf(String name) {
  switch (name) {
    case 'NONE':
      return _$NONE;
    case 'EVERY_ROUND':
      return _$EVERY_ROUND;
    case 'FINAL':
      return _$FINAL;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ActiveLearningEvaluationSchedule> _$values = BuiltSet<
    ActiveLearningEvaluationSchedule>(const <ActiveLearningEvaluationSchedule>[
  _$NONE,
  _$EVERY_ROUND,
  _$FINAL,
]);

class _$ActiveLearningEvaluationScheduleMeta {
  const _$ActiveLearningEvaluationScheduleMeta();
  ActiveLearningEvaluationSchedule get NONE => _$NONE;
  ActiveLearningEvaluationSchedule get EVERY_ROUND => _$EVERY_ROUND;
  ActiveLearningEvaluationSchedule get FINAL => _$FINAL;
  ActiveLearningEvaluationSchedule valueOf(String name) => _$valueOf(name);
  BuiltSet<ActiveLearningEvaluationSchedule> get values => _$values;
}

mixin _$ActiveLearningEvaluationScheduleMixin {
  // ignore: non_constant_identifier_names
  _$ActiveLearningEvaluationScheduleMeta get ActiveLearningEvaluationSchedule =>
      const _$ActiveLearningEvaluationScheduleMeta();
}

Serializer<ActiveLearningEvaluationSchedule>
    _$activeLearningEvaluationScheduleSerializer =
    _$ActiveLearningEvaluationScheduleSerializer();

class _$ActiveLearningEvaluationScheduleSerializer
    implements PrimitiveSerializer<ActiveLearningEvaluationSchedule> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NONE': 'NONE',
    'EVERY_ROUND': 'EVERY_ROUND',
    'FINAL': 'FINAL',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NONE': 'NONE',
    'EVERY_ROUND': 'EVERY_ROUND',
    'FINAL': 'FINAL',
  };

  @override
  final Iterable<Type> types = const <Type>[ActiveLearningEvaluationSchedule];
  @override
  final String wireName = 'ActiveLearningEvaluationSchedule';

  @override
  Object serialize(
          Serializers serializers, ActiveLearningEvaluationSchedule object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ActiveLearningEvaluationSchedule deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ActiveLearningEvaluationSchedule.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
