//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'uniform_depth.g.dart';

/// Every depth from min_depth to max_depth is equally likely.
///
/// Properties:
/// * [method] 
/// * [minDepth] 
/// * [maxDepth] 
@BuiltValue()
abstract class UniformDepth implements Built<UniformDepth, UniformDepthBuilder> {
  @BuiltValueField(wireName: r'method')
  UniformDepthMethodEnum? get method;
  // enum methodEnum {  uniform,  };

  @BuiltValueField(wireName: r'min_depth')
  int? get minDepth;

  @BuiltValueField(wireName: r'max_depth')
  int get maxDepth;

  UniformDepth._();

  factory UniformDepth([void updates(UniformDepthBuilder b)]) = _$UniformDepth;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UniformDepthBuilder b) => b
      ..method = UniformDepthMethodEnum.valueOf('uniform')
      ..minDepth = 1;

  @BuiltValueSerializer(custom: true)
  static Serializer<UniformDepth> get serializer => _$UniformDepthSerializer();
}

class _$UniformDepthSerializer implements PrimitiveSerializer<UniformDepth> {
  @override
  final Iterable<Type> types = const [UniformDepth, _$UniformDepth];

  @override
  final String wireName = r'UniformDepth';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UniformDepth object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.method != null) {
      yield r'method';
      yield serializers.serialize(
        object.method,
        specifiedType: const FullType(UniformDepthMethodEnum),
      );
    }
    if (object.minDepth != null) {
      yield r'min_depth';
      yield serializers.serialize(
        object.minDepth,
        specifiedType: const FullType(int),
      );
    }
    yield r'max_depth';
    yield serializers.serialize(
      object.maxDepth,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    UniformDepth object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UniformDepthBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'method':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(UniformDepthMethodEnum),
          ) as UniformDepthMethodEnum?;
          if (valueDes == null) continue;
          result.method = valueDes;
          break;
        case r'min_depth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.minDepth = valueDes;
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
  UniformDepth deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UniformDepthBuilder();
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

class UniformDepthMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'uniform')
  static const UniformDepthMethodEnum uniform = _$uniformDepthMethodEnum_uniform;

  static Serializer<UniformDepthMethodEnum> get serializer => _$uniformDepthMethodEnumSerializer;

  const UniformDepthMethodEnum._(String name): super(name);

  static BuiltSet<UniformDepthMethodEnum> get values => _$uniformDepthMethodEnumValues;
  static UniformDepthMethodEnum valueOf(String name) => _$uniformDepthMethodEnumValueOf(name);
}

