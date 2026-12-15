//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'draw_from_pool.g.dart';

/// Randomly draws candidates from the candidate pool.
///
/// Properties:
/// * [method] 
@BuiltValue()
abstract class DrawFromPool implements Built<DrawFromPool, DrawFromPoolBuilder> {
  @BuiltValueField(wireName: r'method')
  DrawFromPoolMethodEnum? get method;
  // enum methodEnum {  draw_from_pool,  };

  DrawFromPool._();

  factory DrawFromPool([void updates(DrawFromPoolBuilder b)]) = _$DrawFromPool;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DrawFromPoolBuilder b) => b
      ..method = DrawFromPoolMethodEnum.valueOf('draw_from_pool');

  @BuiltValueSerializer(custom: true)
  static Serializer<DrawFromPool> get serializer => _$DrawFromPoolSerializer();
}

class _$DrawFromPoolSerializer implements PrimitiveSerializer<DrawFromPool> {
  @override
  final Iterable<Type> types = const [DrawFromPool, _$DrawFromPool];

  @override
  final String wireName = r'DrawFromPool';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DrawFromPool object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.method != null) {
      yield r'method';
      yield serializers.serialize(
        object.method,
        specifiedType: const FullType(DrawFromPoolMethodEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    DrawFromPool object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DrawFromPoolBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'method':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DrawFromPoolMethodEnum),
          ) as DrawFromPoolMethodEnum?;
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
  DrawFromPool deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DrawFromPoolBuilder();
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

class DrawFromPoolMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'draw_from_pool')
  static const DrawFromPoolMethodEnum drawFromPool = _$drawFromPoolMethodEnum_drawFromPool;

  static Serializer<DrawFromPoolMethodEnum> get serializer => _$drawFromPoolMethodEnumSerializer;

  const DrawFromPoolMethodEnum._(String name): super(name);

  static BuiltSet<DrawFromPoolMethodEnum> get values => _$drawFromPoolMethodEnumValues;
  static DrawFromPoolMethodEnum valueOf(String name) => _$drawFromPoolMethodEnumValueOf(name);
}

