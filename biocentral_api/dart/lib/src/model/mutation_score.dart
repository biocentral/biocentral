//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/mutation.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mutation_score.g.dart';

/// MutationScore
///
/// Properties:
/// * [mutation] - Single amino acid variant
/// * [value] - Score of the mutation
@BuiltValue()
abstract class MutationScore implements Built<MutationScore, MutationScoreBuilder> {
  /// Single amino acid variant
  @BuiltValueField(wireName: r'mutation')
  Mutation get mutation;

  /// Score of the mutation
  @BuiltValueField(wireName: r'value')
  num get value;

  MutationScore._();

  factory MutationScore([void updates(MutationScoreBuilder b)]) = _$MutationScore;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MutationScoreBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MutationScore> get serializer => _$MutationScoreSerializer();
}

class _$MutationScoreSerializer implements PrimitiveSerializer<MutationScore> {
  @override
  final Iterable<Type> types = const [MutationScore, _$MutationScore];

  @override
  final String wireName = r'MutationScore';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MutationScore object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'mutation';
    yield serializers.serialize(
      object.mutation,
      specifiedType: const FullType(Mutation),
    );
    yield r'value';
    yield serializers.serialize(
      object.value,
      specifiedType: const FullType(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MutationScore object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MutationScoreBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'mutation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Mutation),
          ) as Mutation;
          result.mutation.replace(valueDes);
          break;
        case r'value':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.value = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MutationScore deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MutationScoreBuilder();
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

