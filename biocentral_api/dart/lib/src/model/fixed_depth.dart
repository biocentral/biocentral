//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'fixed_depth.g.dart';

/// Every candidate has the same number of substitutions.
///
/// Properties:
/// * [method] 
/// * [depth] - Substitutions per candidate
@BuiltValue()
abstract class FixedDepth implements Built<FixedDepth, FixedDepthBuilder> {
  @BuiltValueField(wireName: r'method')
  FixedDepthMethodEnum? get method;
  // enum methodEnum {  fixed,  };

  /// Substitutions per candidate
  @BuiltValueField(wireName: r'depth')
  int? get depth;

  FixedDepth._();

  factory FixedDepth([void updates(FixedDepthBuilder b)]) = _$FixedDepth;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FixedDepthBuilder b) => b
      ..method = FixedDepthMethodEnum.valueOf('fixed')
      ..depth = 1;

  @BuiltValueSerializer(custom: true)
  static Serializer<FixedDepth> get serializer => _$FixedDepthSerializer();
}

class _$FixedDepthSerializer implements PrimitiveSerializer<FixedDepth> {
  @override
  final Iterable<Type> types = const [FixedDepth, _$FixedDepth];

  @override
  final String wireName = r'FixedDepth';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FixedDepth object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.method != null) {
      yield r'method';
      yield serializers.serialize(
        object.method,
        specifiedType: const FullType(FixedDepthMethodEnum),
      );
    }
    if (object.depth != null) {
      yield r'depth';
      yield serializers.serialize(
        object.depth,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    FixedDepth object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FixedDepthBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'method':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(FixedDepthMethodEnum),
          ) as FixedDepthMethodEnum?;
          if (valueDes == null) continue;
          result.method = valueDes;
          break;
        case r'depth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.depth = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FixedDepth deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FixedDepthBuilder();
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

class FixedDepthMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'fixed')
  static const FixedDepthMethodEnum fixed = _$fixedDepthMethodEnum_fixed;

  static Serializer<FixedDepthMethodEnum> get serializer => _$fixedDepthMethodEnumSerializer;

  const FixedDepthMethodEnum._(String name): super(name);

  static BuiltSet<FixedDepthMethodEnum> get values => _$fixedDepthMethodEnumValues;
  static FixedDepthMethodEnum valueOf(String name) => _$fixedDepthMethodEnumValueOf(name);
}

