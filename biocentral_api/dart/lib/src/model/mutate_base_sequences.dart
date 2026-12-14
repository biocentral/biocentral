//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/substitution_depth.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mutate_base_sequences.g.dart';

/// Mutates the base sequences of the iteration.
///
/// Properties:
/// * [substitutionDepth] 
/// * [method] 
@BuiltValue()
abstract class MutateBaseSequences implements Built<MutateBaseSequences, MutateBaseSequencesBuilder> {
  @BuiltValueField(wireName: r'substitution_depth')
  SubstitutionDepth? get substitutionDepth;

  @BuiltValueField(wireName: r'method')
  MutateBaseSequencesMethodEnum? get method;
  // enum methodEnum {  mutate_base_sequences,  };

  MutateBaseSequences._();

  factory MutateBaseSequences([void updates(MutateBaseSequencesBuilder b)]) = _$MutateBaseSequences;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MutateBaseSequencesBuilder b) => b
      ..method = MutateBaseSequencesMethodEnum.valueOf('mutate_base_sequences');

  @BuiltValueSerializer(custom: true)
  static Serializer<MutateBaseSequences> get serializer => _$MutateBaseSequencesSerializer();
}

class _$MutateBaseSequencesSerializer implements PrimitiveSerializer<MutateBaseSequences> {
  @override
  final Iterable<Type> types = const [MutateBaseSequences, _$MutateBaseSequences];

  @override
  final String wireName = r'MutateBaseSequences';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MutateBaseSequences object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.substitutionDepth != null) {
      yield r'substitution_depth';
      yield serializers.serialize(
        object.substitutionDepth,
        specifiedType: const FullType(SubstitutionDepth),
      );
    }
    if (object.method != null) {
      yield r'method';
      yield serializers.serialize(
        object.method,
        specifiedType: const FullType(MutateBaseSequencesMethodEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MutateBaseSequences object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MutateBaseSequencesBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'substitution_depth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SubstitutionDepth),
          ) as SubstitutionDepth?;
          if (valueDes == null) continue;
          result.substitutionDepth.replace(valueDes);
          break;
        case r'method':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MutateBaseSequencesMethodEnum),
          ) as MutateBaseSequencesMethodEnum?;
          if (valueDes == null) continue;
          result.method = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MutateBaseSequences deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MutateBaseSequencesBuilder();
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

class MutateBaseSequencesMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mutate_base_sequences')
  static const MutateBaseSequencesMethodEnum mutateBaseSequences = _$mutateBaseSequencesMethodEnum_mutateBaseSequences;

  static Serializer<MutateBaseSequencesMethodEnum> get serializer => _$mutateBaseSequencesMethodEnumSerializer;

  const MutateBaseSequencesMethodEnum._(String name): super(name);

  static BuiltSet<MutateBaseSequencesMethodEnum> get values => _$mutateBaseSequencesMethodEnumValues;
  static MutateBaseSequencesMethodEnum valueOf(String name) => _$mutateBaseSequencesMethodEnumValueOf(name);
}

