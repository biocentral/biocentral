//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'active_learning_evaluation_schedule.g.dart';

class ActiveLearningEvaluationSchedule extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NONE')
  static const ActiveLearningEvaluationSchedule NONE = _$NONE;
  @BuiltValueEnumConst(wireName: r'EVERY_ROUND')
  static const ActiveLearningEvaluationSchedule EVERY_ROUND = _$EVERY_ROUND;
  @BuiltValueEnumConst(wireName: r'FINAL')
  static const ActiveLearningEvaluationSchedule FINAL = _$FINAL;

  static Serializer<ActiveLearningEvaluationSchedule> get serializer => _$activeLearningEvaluationScheduleSerializer;

  const ActiveLearningEvaluationSchedule._(String name): super(name);

  static BuiltSet<ActiveLearningEvaluationSchedule> get values => _$values;
  static ActiveLearningEvaluationSchedule valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ActiveLearningEvaluationScheduleMixin = Object with _$ActiveLearningEvaluationScheduleMixin;

