//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/model_output_meta_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/mutation_score.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mutation_output.g.dart';

/// Mutation-based output (single amino acid variants).
///
/// Properties:
/// * [kind] 
/// * [output] - Metadata of the output
/// * [values] - Mutation scores
@BuiltValue()
abstract class MutationOutput implements Built<MutationOutput, MutationOutputBuilder> {
  @BuiltValueField(wireName: r'kind')
  MutationOutputKindEnum? get kind;
  // enum kindEnum {  mutation,  };

  /// Metadata of the output
  @BuiltValueField(wireName: r'output')
  ModelOutputMetaData get output;

  /// Mutation scores
  @BuiltValueField(wireName: r'values')
  BuiltList<MutationScore> get values;

  MutationOutput._();

  factory MutationOutput([void updates(MutationOutputBuilder b)]) = _$MutationOutput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MutationOutputBuilder b) => b
      ..kind = MutationOutputKindEnum.valueOf('mutation');

  @BuiltValueSerializer(custom: true)
  static Serializer<MutationOutput> get serializer => _$MutationOutputSerializer();
}

class _$MutationOutputSerializer implements PrimitiveSerializer<MutationOutput> {
  @override
  final Iterable<Type> types = const [MutationOutput, _$MutationOutput];

  @override
  final String wireName = r'MutationOutput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MutationOutput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.kind != null) {
      yield r'kind';
      yield serializers.serialize(
        object.kind,
        specifiedType: const FullType(MutationOutputKindEnum),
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
      specifiedType: const FullType(BuiltList, [FullType(MutationScore)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MutationOutput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MutationOutputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MutationOutputKindEnum),
          ) as MutationOutputKindEnum?;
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
            specifiedType: const FullType(BuiltList, [FullType(MutationScore)]),
          ) as BuiltList<MutationScore>;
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
  MutationOutput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MutationOutputBuilder();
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

class MutationOutputKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mutation')
  static const MutationOutputKindEnum mutation = _$mutationOutputKindEnum_mutation;

  static Serializer<MutationOutputKindEnum> get serializer => _$mutationOutputKindEnumSerializer;

  const MutationOutputKindEnum._(String name): super(name);

  static BuiltSet<MutationOutputKindEnum> get values => _$mutationOutputKindEnumValues;
  static MutationOutputKindEnum valueOf(String name) => _$mutationOutputKindEnumValueOf(name);
}

