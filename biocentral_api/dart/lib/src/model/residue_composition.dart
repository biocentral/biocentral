//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'residue_composition.g.dart';

/// ResidueComposition
///
/// Properties:
/// * [count] - Number of occurrences in the sequence
/// * [percent] - Percentage of the full sequence length
@BuiltValue()
abstract class ResidueComposition implements Built<ResidueComposition, ResidueCompositionBuilder> {
  /// Number of occurrences in the sequence
  @BuiltValueField(wireName: r'count')
  int get count;

  /// Percentage of the full sequence length
  @BuiltValueField(wireName: r'percent')
  num get percent;

  ResidueComposition._();

  factory ResidueComposition([void updates(ResidueCompositionBuilder b)]) = _$ResidueComposition;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ResidueCompositionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ResidueComposition> get serializer => _$ResidueCompositionSerializer();
}

class _$ResidueCompositionSerializer implements PrimitiveSerializer<ResidueComposition> {
  @override
  final Iterable<Type> types = const [ResidueComposition, _$ResidueComposition];

  @override
  final String wireName = r'ResidueComposition';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ResidueComposition object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'count';
    yield serializers.serialize(
      object.count,
      specifiedType: const FullType(int),
    );
    yield r'percent';
    yield serializers.serialize(
      object.percent,
      specifiedType: const FullType(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ResidueComposition object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ResidueCompositionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.count = valueDes;
          break;
        case r'percent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.percent = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ResidueComposition deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ResidueCompositionBuilder();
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

