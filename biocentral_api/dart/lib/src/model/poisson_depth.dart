//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'poisson_depth.g.dart';

/// Depths follow a Poisson distribution, truncated to 1..max_depth.
///
/// Properties:
/// * [method] 
/// * [mean] - Mean of the untruncated distribution
/// * [maxDepth] 
@BuiltValue()
abstract class PoissonDepth implements Built<PoissonDepth, PoissonDepthBuilder> {
  @BuiltValueField(wireName: r'method')
  PoissonDepthMethodEnum? get method;
  // enum methodEnum {  poisson,  };

  /// Mean of the untruncated distribution
  @BuiltValueField(wireName: r'mean')
  num get mean;

  @BuiltValueField(wireName: r'max_depth')
  int get maxDepth;

  PoissonDepth._();

  factory PoissonDepth([void updates(PoissonDepthBuilder b)]) = _$PoissonDepth;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PoissonDepthBuilder b) => b
      ..method = PoissonDepthMethodEnum.valueOf('poisson');

  @BuiltValueSerializer(custom: true)
  static Serializer<PoissonDepth> get serializer => _$PoissonDepthSerializer();
}

class _$PoissonDepthSerializer implements PrimitiveSerializer<PoissonDepth> {
  @override
  final Iterable<Type> types = const [PoissonDepth, _$PoissonDepth];

  @override
  final String wireName = r'PoissonDepth';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PoissonDepth object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.method != null) {
      yield r'method';
      yield serializers.serialize(
        object.method,
        specifiedType: const FullType(PoissonDepthMethodEnum),
      );
    }
    yield r'mean';
    yield serializers.serialize(
      object.mean,
      specifiedType: const FullType(num),
    );
    yield r'max_depth';
    yield serializers.serialize(
      object.maxDepth,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PoissonDepth object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PoissonDepthBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'method':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PoissonDepthMethodEnum),
          ) as PoissonDepthMethodEnum?;
          if (valueDes == null) continue;
          result.method = valueDes;
          break;
        case r'mean':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.mean = valueDes;
          break;
        case r'max_depth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.maxDepth = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PoissonDepth deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PoissonDepthBuilder();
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

class PoissonDepthMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'poisson')
  static const PoissonDepthMethodEnum poisson = _$poissonDepthMethodEnum_poisson;

  static Serializer<PoissonDepthMethodEnum> get serializer => _$poissonDepthMethodEnumSerializer;

  const PoissonDepthMethodEnum._(String name): super(name);

  static BuiltSet<PoissonDepthMethodEnum> get values => _$poissonDepthMethodEnumValues;
  static PoissonDepthMethodEnum valueOf(String name) => _$poissonDepthMethodEnumValueOf(name);
}

