//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/model_output_meta_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'per_sequence_class_output.g.dart';

/// Per-sequence categorical output.
///
/// Properties:
/// * [kind] 
/// * [output] - Metadata of the output, including its classes
/// * [values] - Class shortcut
@BuiltValue()
abstract class PerSequenceClassOutput implements Built<PerSequenceClassOutput, PerSequenceClassOutputBuilder> {
  @BuiltValueField(wireName: r'kind')
  PerSequenceClassOutputKindEnum? get kind;
  // enum kindEnum {  per_sequence_class,  };

  /// Metadata of the output, including its classes
  @BuiltValueField(wireName: r'output')
  ModelOutputMetaData get output;

  /// Class shortcut
  @BuiltValueField(wireName: r'values')
  String get values;

  PerSequenceClassOutput._();

  factory PerSequenceClassOutput([void updates(PerSequenceClassOutputBuilder b)]) = _$PerSequenceClassOutput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PerSequenceClassOutputBuilder b) => b
      ..kind = PerSequenceClassOutputKindEnum.valueOf('per_sequence_class');

  @BuiltValueSerializer(custom: true)
  static Serializer<PerSequenceClassOutput> get serializer => _$PerSequenceClassOutputSerializer();
}

class _$PerSequenceClassOutputSerializer implements PrimitiveSerializer<PerSequenceClassOutput> {
  @override
  final Iterable<Type> types = const [PerSequenceClassOutput, _$PerSequenceClassOutput];

  @override
  final String wireName = r'PerSequenceClassOutput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PerSequenceClassOutput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.kind != null) {
      yield r'kind';
      yield serializers.serialize(
        object.kind,
        specifiedType: const FullType(PerSequenceClassOutputKindEnum),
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
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PerSequenceClassOutput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PerSequenceClassOutputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PerSequenceClassOutputKindEnum),
          ) as PerSequenceClassOutputKindEnum?;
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
            specifiedType: const FullType(String),
          ) as String;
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
  PerSequenceClassOutput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PerSequenceClassOutputBuilder();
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

class PerSequenceClassOutputKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'per_sequence_class')
  static const PerSequenceClassOutputKindEnum perSequenceClass = _$perSequenceClassOutputKindEnum_perSequenceClass;

  static Serializer<PerSequenceClassOutputKindEnum> get serializer => _$perSequenceClassOutputKindEnumSerializer;

  const PerSequenceClassOutputKindEnum._(String name): super(name);

  static BuiltSet<PerSequenceClassOutputKindEnum> get values => _$perSequenceClassOutputKindEnumValues;
  static PerSequenceClassOutputKindEnum valueOf(String name) => _$perSequenceClassOutputKindEnumValueOf(name);
}

