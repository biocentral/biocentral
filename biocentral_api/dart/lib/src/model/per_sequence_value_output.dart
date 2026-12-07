//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/model_output_meta_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'per_sequence_value_output.g.dart';

/// Per-sequence continuous output.
///
/// Properties:
/// * [kind] 
/// * [output] - Metadata of the output, including value range and unit
/// * [values] - Value of the sequence
@BuiltValue()
abstract class PerSequenceValueOutput implements Built<PerSequenceValueOutput, PerSequenceValueOutputBuilder> {
  @BuiltValueField(wireName: r'kind')
  PerSequenceValueOutputKindEnum? get kind;
  // enum kindEnum {  per_sequence_value,  };

  /// Metadata of the output, including value range and unit
  @BuiltValueField(wireName: r'output')
  ModelOutputMetaData get output;

  /// Value of the sequence
  @BuiltValueField(wireName: r'values')
  num get values;

  PerSequenceValueOutput._();

  factory PerSequenceValueOutput([void updates(PerSequenceValueOutputBuilder b)]) = _$PerSequenceValueOutput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PerSequenceValueOutputBuilder b) => b
      ..kind = PerSequenceValueOutputKindEnum.valueOf('per_sequence_value');

  @BuiltValueSerializer(custom: true)
  static Serializer<PerSequenceValueOutput> get serializer => _$PerSequenceValueOutputSerializer();
}

class _$PerSequenceValueOutputSerializer implements PrimitiveSerializer<PerSequenceValueOutput> {
  @override
  final Iterable<Type> types = const [PerSequenceValueOutput, _$PerSequenceValueOutput];

  @override
  final String wireName = r'PerSequenceValueOutput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PerSequenceValueOutput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.kind != null) {
      yield r'kind';
      yield serializers.serialize(
        object.kind,
        specifiedType: const FullType(PerSequenceValueOutputKindEnum),
      );
    }
    yield r'output';
    yield serializers.serialize(
      object.output,
      specifiedType: const FullType(ModelOutputMetaData),
    );
    yield r'values';
    yield serializers.serialize(
      object.values,
      specifiedType: const FullType(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PerSequenceValueOutput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PerSequenceValueOutputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PerSequenceValueOutputKindEnum),
          ) as PerSequenceValueOutputKindEnum?;
          if (valueDes == null) continue;
          result.kind = valueDes;
          break;
        case r'output':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ModelOutputMetaData),
          ) as ModelOutputMetaData;
          result.output.replace(valueDes);
          break;
        case r'values':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.values = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PerSequenceValueOutput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PerSequenceValueOutputBuilder();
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

class PerSequenceValueOutputKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'per_sequence_value')
  static const PerSequenceValueOutputKindEnum perSequenceValue = _$perSequenceValueOutputKindEnum_perSequenceValue;

  static Serializer<PerSequenceValueOutputKindEnum> get serializer => _$perSequenceValueOutputKindEnumSerializer;

  const PerSequenceValueOutputKindEnum._(String name): super(name);

  static BuiltSet<PerSequenceValueOutputKindEnum> get values => _$perSequenceValueOutputKindEnumValues;
  static PerSequenceValueOutputKindEnum valueOf(String name) => _$perSequenceValueOutputKindEnumValueOf(name);
}

