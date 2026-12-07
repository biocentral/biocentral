//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/model_output_meta_data.dart';
import 'package:biocentral_api/src/model/per_sequence_class_output.dart';
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/per_residue_class_output.dart';
import 'package:biocentral_api/src/model/per_sequence_value_output.dart';
import 'package:biocentral_api/src/model/per_residue_value_output.dart';
import 'package:biocentral_api/src/model/mutation_output.dart';
import 'package:biocentral_api/src/model/mutation_score.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/one_of.dart';

part 'task_dto_predictions_value_inner.g.dart';

/// TaskDTOPredictionsValueInner
///
/// Properties:
/// * [kind] 
/// * [output] - Metadata of the output
/// * [values] - Mutation scores
@BuiltValue()
abstract class TaskDTOPredictionsValueInner implements Built<TaskDTOPredictionsValueInner, TaskDTOPredictionsValueInnerBuilder> {
  /// One Of [MutationOutput], [PerResidueClassOutput], [PerResidueValueOutput], [PerSequenceClassOutput], [PerSequenceValueOutput]
  OneOf get oneOf;

  static const String discriminatorFieldName = r'kind';

  static const Map<String, Type> discriminatorMapping = {
    r'mutation': MutationOutput,
    r'per_residue_class': PerResidueClassOutput,
    r'per_residue_value': PerResidueValueOutput,
    r'per_sequence_class': PerSequenceClassOutput,
    r'per_sequence_value': PerSequenceValueOutput,
  };

  TaskDTOPredictionsValueInner._();

  factory TaskDTOPredictionsValueInner([void updates(TaskDTOPredictionsValueInnerBuilder b)]) = _$TaskDTOPredictionsValueInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TaskDTOPredictionsValueInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TaskDTOPredictionsValueInner> get serializer => _$TaskDTOPredictionsValueInnerSerializer();
}

extension TaskDTOPredictionsValueInnerDiscriminatorExt on TaskDTOPredictionsValueInner {
    String? get discriminatorValue {
        if (this is MutationOutput) {
            return r'mutation';
        }
        if (this is PerResidueClassOutput) {
            return r'per_residue_class';
        }
        if (this is PerResidueValueOutput) {
            return r'per_residue_value';
        }
        if (this is PerSequenceClassOutput) {
            return r'per_sequence_class';
        }
        if (this is PerSequenceValueOutput) {
            return r'per_sequence_value';
        }
        return null;
    }
}
extension TaskDTOPredictionsValueInnerBuilderDiscriminatorExt on TaskDTOPredictionsValueInnerBuilder {
    String? get discriminatorValue {
        if (this is MutationOutputBuilder) {
            return r'mutation';
        }
        if (this is PerResidueClassOutputBuilder) {
            return r'per_residue_class';
        }
        if (this is PerResidueValueOutputBuilder) {
            return r'per_residue_value';
        }
        if (this is PerSequenceClassOutputBuilder) {
            return r'per_sequence_class';
        }
        if (this is PerSequenceValueOutputBuilder) {
            return r'per_sequence_value';
        }
        return null;
    }
}

class _$TaskDTOPredictionsValueInnerSerializer implements PrimitiveSerializer<TaskDTOPredictionsValueInner> {
  @override
  final Iterable<Type> types = const [TaskDTOPredictionsValueInner, _$TaskDTOPredictionsValueInner];

  @override
  final String wireName = r'TaskDTOPredictionsValueInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TaskDTOPredictionsValueInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    TaskDTOPredictionsValueInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final oneOf = object.oneOf;
    return serializers.serialize(oneOf.value, specifiedType: FullType(oneOf.valueType))!;
  }

  @override
  TaskDTOPredictionsValueInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TaskDTOPredictionsValueInnerBuilder();
    Object? oneOfDataSrc;
    final serializedList = (serialized as Iterable<Object?>).toList();
    final discIndex = serializedList.indexOf(TaskDTOPredictionsValueInner.discriminatorFieldName) + 1;
    final discValue = serializers.deserialize(serializedList[discIndex], specifiedType: FullType(String)) as String;
    oneOfDataSrc = serialized;
    final oneOfTypes = [MutationOutput, PerResidueClassOutput, PerResidueValueOutput, PerSequenceClassOutput, PerSequenceValueOutput, ];
    Object oneOfResult;
    Type oneOfType;
    switch (discValue) {
      case r'mutation':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(MutationOutput),
        ) as MutationOutput;
        oneOfType = MutationOutput;
        break;
      case r'per_residue_class':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(PerResidueClassOutput),
        ) as PerResidueClassOutput;
        oneOfType = PerResidueClassOutput;
        break;
      case r'per_residue_value':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(PerResidueValueOutput),
        ) as PerResidueValueOutput;
        oneOfType = PerResidueValueOutput;
        break;
      case r'per_sequence_class':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(PerSequenceClassOutput),
        ) as PerSequenceClassOutput;
        oneOfType = PerSequenceClassOutput;
        break;
      case r'per_sequence_value':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(PerSequenceValueOutput),
        ) as PerSequenceValueOutput;
        oneOfType = PerSequenceValueOutput;
        break;
      default:
        throw UnsupportedError("Couldn't deserialize oneOf for the discriminator value: ${discValue}");
    }
    result.oneOf = OneOfDynamic(typeIndex: oneOfTypes.indexOf(oneOfType), types: oneOfTypes, value: oneOfResult);
    return result.build();
  }
}

class TaskDTOPredictionsValueInnerKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mutation')
  static const TaskDTOPredictionsValueInnerKindEnum mutation = _$taskDTOPredictionsValueInnerKindEnum_mutation;

  static Serializer<TaskDTOPredictionsValueInnerKindEnum> get serializer => _$taskDTOPredictionsValueInnerKindEnumSerializer;

  const TaskDTOPredictionsValueInnerKindEnum._(String name): super(name);

  static BuiltSet<TaskDTOPredictionsValueInnerKindEnum> get values => _$taskDTOPredictionsValueInnerKindEnumValues;
  static TaskDTOPredictionsValueInnerKindEnum valueOf(String name) => _$taskDTOPredictionsValueInnerKindEnumValueOf(name);
}

