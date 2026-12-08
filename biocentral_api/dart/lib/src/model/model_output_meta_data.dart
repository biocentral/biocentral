//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/output_type.dart';
import 'package:biocentral_api/src/model/output_class.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'model_output_meta_data.g.dart';

/// ModelOutputMetaData
///
/// Properties:
/// * [name] - Name of the output
/// * [description] - Description of the output
/// * [outputType] - Type of output
/// * [valueType] - Type of output values
/// * [classes] - List of output classes for categorical outputs
/// * [valueRange] - Value range of predictions for continuous outputs
/// * [unit] - Optional unit for numerical outputs
/// * [higherIs] - Interpretation of higher values for continuous outputs (e.g. 'ordered' or 'disordered')
/// * [threshold] - Optional threshold separating two interpretations of a continuous output
@BuiltValue()
abstract class ModelOutputMetaData implements Built<ModelOutputMetaData, ModelOutputMetaDataBuilder> {
  /// Name of the output
  @BuiltValueField(wireName: r'name')
  String get name;

  /// Description of the output
  @BuiltValueField(wireName: r'description')
  String get description;

  /// Type of output
  @BuiltValueField(wireName: r'output_type')
  OutputType get outputType;
  // enum outputTypeEnum {  per_residue,  per_sequence,  mutation,  };

  /// Type of output values
  @BuiltValueField(wireName: r'value_type')
  String get valueType;

  /// List of output classes for categorical outputs
  @BuiltValueField(wireName: r'classes')
  BuiltList<OutputClass>? get classes;

  /// Value range of predictions for continuous outputs
  @BuiltValueField(wireName: r'value_range')
  BuiltList<JsonObject?>? get valueRange;

  /// Optional unit for numerical outputs
  @BuiltValueField(wireName: r'unit')
  String? get unit;

  /// Interpretation of higher values for continuous outputs (e.g. 'ordered' or 'disordered')
  @BuiltValueField(wireName: r'higher_is')
  String? get higherIs;

  /// Optional threshold separating two interpretations of a continuous output
  @BuiltValueField(wireName: r'threshold')
  num? get threshold;

  ModelOutputMetaData._();

  factory ModelOutputMetaData([void updates(ModelOutputMetaDataBuilder b)]) = _$ModelOutputMetaData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ModelOutputMetaDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ModelOutputMetaData> get serializer => _$ModelOutputMetaDataSerializer();
}

class _$ModelOutputMetaDataSerializer implements PrimitiveSerializer<ModelOutputMetaData> {
  @override
  final Iterable<Type> types = const [ModelOutputMetaData, _$ModelOutputMetaData];

  @override
  final String wireName = r'ModelOutputMetaData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ModelOutputMetaData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
    yield r'output_type';
    yield serializers.serialize(
      object.outputType,
      specifiedType: const FullType(OutputType),
    );
    yield r'value_type';
    yield serializers.serialize(
      object.valueType,
      specifiedType: const FullType(String),
    );
    if (object.classes != null) {
      yield r'classes';
      yield serializers.serialize(
        object.classes,
        specifiedType: const FullType.nullable(BuiltList, [FullType(OutputClass)]),
      );
    }
    if (object.valueRange != null) {
      yield r'value_range';
      yield serializers.serialize(
        object.valueRange,
        specifiedType: const FullType.nullable(BuiltList, [FullType.nullable(JsonObject)]),
      );
    }
    if (object.unit != null) {
      yield r'unit';
      yield serializers.serialize(
        object.unit,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.higherIs != null) {
      yield r'higher_is';
      yield serializers.serialize(
        object.higherIs,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.threshold != null) {
      yield r'threshold';
      yield serializers.serialize(
        object.threshold,
        specifiedType: const FullType.nullable(num),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ModelOutputMetaData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ModelOutputMetaDataBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
          break;
        case r'output_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(OutputType),
          ) as OutputType;
          result.outputType = valueDes;
          break;
        case r'value_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.valueType = valueDes;
          break;
        case r'classes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(OutputClass)]),
          ) as BuiltList<OutputClass>?;
          if (valueDes == null) continue;
          result.classes.replace(valueDes);
          break;
        case r'value_range':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType.nullable(JsonObject)]),
          ) as BuiltList<JsonObject?>?;
          if (valueDes == null) continue;
          result.valueRange.replace(valueDes);
          break;
        case r'unit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.unit = valueDes;
          break;
        case r'higher_is':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.higherIs = valueDes;
          break;
        case r'threshold':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.threshold = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ModelOutputMetaData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ModelOutputMetaDataBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

