//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/model_output_meta_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'per_residue_class_output.g.dart';

/// Per-residue categorical output. One class shortcut per residue (string aligned to the sequence).
///
/// Properties:
/// * [kind] 
/// * [output] - Metadata of the output, including its classes
/// * [values] - Class shortcuts, one character per residue
@BuiltValue()
abstract class PerResidueClassOutput implements Built<PerResidueClassOutput, PerResidueClassOutputBuilder> {
  @BuiltValueField(wireName: r'kind')
  PerResidueClassOutputKindEnum? get kind;
  // enum kindEnum {  per_residue_class,  };

  /// Metadata of the output, including its classes
  @BuiltValueField(wireName: r'output')
  ModelOutputMetaData get output;

  /// Class shortcuts, one character per residue
  @BuiltValueField(wireName: r'values')
  String get values;

  PerResidueClassOutput._();

  factory PerResidueClassOutput([void updates(PerResidueClassOutputBuilder b)]) = _$PerResidueClassOutput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PerResidueClassOutputBuilder b) => b
      ..kind = PerResidueClassOutputKindEnum.valueOf('per_residue_class');

  @BuiltValueSerializer(custom: true)
  static Serializer<PerResidueClassOutput> get serializer => _$PerResidueClassOutputSerializer();
}

class _$PerResidueClassOutputSerializer implements PrimitiveSerializer<PerResidueClassOutput> {
  @override
  final Iterable<Type> types = const [PerResidueClassOutput, _$PerResidueClassOutput];

  @override
  final String wireName = r'PerResidueClassOutput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PerResidueClassOutput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.kind != null) {
      yield r'kind';
      yield serializers.serialize(
        object.kind,
        specifiedType: const FullType(PerResidueClassOutputKindEnum),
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
    PerResidueClassOutput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PerResidueClassOutputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PerResidueClassOutputKindEnum),
          ) as PerResidueClassOutputKindEnum?;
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
  PerResidueClassOutput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PerResidueClassOutputBuilder();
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

class PerResidueClassOutputKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'per_residue_class')
  static const PerResidueClassOutputKindEnum perResidueClass = _$perResidueClassOutputKindEnum_perResidueClass;

  static Serializer<PerResidueClassOutputKindEnum> get serializer => _$perResidueClassOutputKindEnumSerializer;

  const PerResidueClassOutputKindEnum._(String name): super(name);

  static BuiltSet<PerResidueClassOutputKindEnum> get values => _$perResidueClassOutputKindEnumValues;
  static PerResidueClassOutputKindEnum valueOf(String name) => _$perResidueClassOutputKindEnumValueOf(name);
}

