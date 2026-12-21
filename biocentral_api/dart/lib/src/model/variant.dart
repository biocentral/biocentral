//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/mutation.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'variant.g.dart';

/// Represents one or more mutations that define a variant sequence. Examples: - Single: \"A15G\" -> [Mutation(A, 15, G)] - Double: \"A15G:K20R\" -> [Mutation(A, 15, G), Mutation(K, 20, R)]
///
/// Properties:
/// * [mutations] - List of mutations in this variant
/// * [wtSequence] - Reference wild-type sequence
@BuiltValue()
abstract class Variant implements Built<Variant, VariantBuilder> {
  /// List of mutations in this variant
  @BuiltValueField(wireName: r'mutations')
  BuiltList<Mutation> get mutations;

  /// Reference wild-type sequence
  @BuiltValueField(wireName: r'wt_sequence')
  String? get wtSequence;

  Variant._();

  factory Variant([void updates(VariantBuilder b)]) = _$Variant;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(VariantBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Variant> get serializer => _$VariantSerializer();
}

class _$VariantSerializer implements PrimitiveSerializer<Variant> {
  @override
  final Iterable<Type> types = const [Variant, _$Variant];

  @override
  final String wireName = r'Variant';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Variant object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'mutations';
    yield serializers.serialize(
      object.mutations,
      specifiedType: const FullType(BuiltList, [FullType(Mutation)]),
    );
    if (object.wtSequence != null) {
      yield r'wt_sequence';
      yield serializers.serialize(
        object.wtSequence,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Variant object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required VariantBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'mutations':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Mutation)]),
          ) as BuiltList<Mutation>;
          result.mutations.replace(valueDes);
          break;
        case r'wt_sequence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.wtSequence = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Variant deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = VariantBuilder();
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

