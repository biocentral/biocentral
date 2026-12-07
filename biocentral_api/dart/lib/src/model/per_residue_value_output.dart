//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/model_output_meta_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'per_residue_value_output.g.dart';

/// Per-residue continuous output. One value per residue.
///
/// Properties:
/// * [kind] 
/// * [output] - Metadata of the output, including value range and unit
/// * [values] - One value per residue
@BuiltValue()
abstract class PerResidueValueOutput implements Built<PerResidueValueOutput, PerResidueValueOutputBuilder> {
  @BuiltValueField(wireName: r'kind')
  PerResidueValueOutputKindEnum? get kind;
  // enum kindEnum {  per_residue_value,  };

  /// Metadata of the output, including value range and unit
  @BuiltValueField(wireName: r'output')
  ModelOutputMetaData get output;

  /// One value per residue
  @BuiltValueField(wireName: r'values')
  BuiltList<num> get values;

  PerResidueValueOutput._();

  factory PerResidueValueOutput([void updates(PerResidueValueOutputBuilder b)]) = _$PerResidueValueOutput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PerResidueValueOutputBuilder b) => b
      ..kind = PerResidueValueOutputKindEnum.valueOf('per_residue_value');

  @BuiltValueSerializer(custom: true)
  static Serializer<PerResidueValueOutput> get serializer => _$PerResidueValueOutputSerializer();
}

class _$PerResidueValueOutputSerializer implements PrimitiveSerializer<PerResidueValueOutput> {
  @override
  final Iterable<Type> types = const [PerResidueValueOutput, _$PerResidueValueOutput];

  @override
  final String wireName = r'PerResidueValueOutput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PerResidueValueOutput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.kind != null) {
      yield r'kind';
      yield serializers.serialize(
        object.kind,
        specifiedType: const FullType(PerResidueValueOutputKindEnum),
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
      specifiedType: const FullType(BuiltList, [FullType(num)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PerResidueValueOutput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PerResidueValueOutputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PerResidueValueOutputKindEnum),
          ) as PerResidueValueOutputKindEnum?;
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
            specifiedType: const FullType(BuiltList, [FullType(num)]),
          ) as BuiltList<num>;
          result.values.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PerResidueValueOutput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PerResidueValueOutputBuilder();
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

class PerResidueValueOutputKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'per_residue_value')
  static const PerResidueValueOutputKindEnum perResidueValue = _$perResidueValueOutputKindEnum_perResidueValue;

  static Serializer<PerResidueValueOutputKindEnum> get serializer => _$perResidueValueOutputKindEnumSerializer;

  const PerResidueValueOutputKindEnum._(String name): super(name);

  static BuiltSet<PerResidueValueOutputKindEnum> get values => _$perResidueValueOutputKindEnumValues;
  static PerResidueValueOutputKindEnum valueOf(String name) => _$perResidueValueOutputKindEnumValueOf(name);
}

