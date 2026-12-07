//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'half_life.g.dart';

/// HalfLife
///
/// Properties:
/// * [hours] - Estimated half-life in hours, None if unknown
/// * [isLowerBound] - True if the half-life is reported as '>hours'
@BuiltValue()
abstract class HalfLife implements Built<HalfLife, HalfLifeBuilder> {
  /// Estimated half-life in hours, None if unknown
  @BuiltValueField(wireName: r'hours')
  num? get hours;

  /// True if the half-life is reported as '>hours'
  @BuiltValueField(wireName: r'is_lower_bound')
  bool? get isLowerBound;

  HalfLife._();

  factory HalfLife([void updates(HalfLifeBuilder b)]) = _$HalfLife;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(HalfLifeBuilder b) => b
      ..isLowerBound = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<HalfLife> get serializer => _$HalfLifeSerializer();
}

class _$HalfLifeSerializer implements PrimitiveSerializer<HalfLife> {
  @override
  final Iterable<Type> types = const [HalfLife, _$HalfLife];

  @override
  final String wireName = r'HalfLife';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    HalfLife object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.hours != null) {
      yield r'hours';
      yield serializers.serialize(
        object.hours,
        specifiedType: const FullType.nullable(num),
      );
    }
    if (object.isLowerBound != null) {
      yield r'is_lower_bound';
      yield serializers.serialize(
        object.isLowerBound,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    HalfLife object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required HalfLifeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'hours':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.hours = valueDes;
          break;
        case r'is_lower_bound':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isLowerBound = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  HalfLife deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = HalfLifeBuilder();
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

