//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/substitution_depth.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mutate_best_measured.g.dart';

/// Mutates the best variants measured so far, ranked by label.
///
/// Properties:
/// * [substitutionDepth] 
/// * [method] 
/// * [topK] - Number of best variants to mutate, all if omitted
@BuiltValue()
abstract class MutateBestMeasured implements Built<MutateBestMeasured, MutateBestMeasuredBuilder> {
  @BuiltValueField(wireName: r'substitution_depth')
  SubstitutionDepth? get substitutionDepth;

  @BuiltValueField(wireName: r'method')
  MutateBestMeasuredMethodEnum? get method;
  // enum methodEnum {  mutate_best_measured,  };

  /// Number of best variants to mutate, all if omitted
  @BuiltValueField(wireName: r'top_k')
  int? get topK;

  MutateBestMeasured._();

  factory MutateBestMeasured([void updates(MutateBestMeasuredBuilder b)]) = _$MutateBestMeasured;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MutateBestMeasuredBuilder b) => b
      ..method = MutateBestMeasuredMethodEnum.valueOf('mutate_best_measured');

  @BuiltValueSerializer(custom: true)
  static Serializer<MutateBestMeasured> get serializer => _$MutateBestMeasuredSerializer();
}

class _$MutateBestMeasuredSerializer implements PrimitiveSerializer<MutateBestMeasured> {
  @override
  final Iterable<Type> types = const [MutateBestMeasured, _$MutateBestMeasured];

  @override
  final String wireName = r'MutateBestMeasured';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MutateBestMeasured object, {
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
        specifiedType: const FullType(MutateBestMeasuredMethodEnum),
      );
    }
    if (object.topK != null) {
      yield r'top_k';
      yield serializers.serialize(
        object.topK,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MutateBestMeasured object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MutateBestMeasuredBuilder result,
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
            specifiedType: const FullType.nullable(MutateBestMeasuredMethodEnum),
          ) as MutateBestMeasuredMethodEnum?;
          if (valueDes == null) continue;
          result.method = valueDes;
          break;
        case r'top_k':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.topK = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MutateBestMeasured deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MutateBestMeasuredBuilder();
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

class MutateBestMeasuredMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mutate_best_measured')
  static const MutateBestMeasuredMethodEnum mutateBestMeasured = _$mutateBestMeasuredMethodEnum_mutateBestMeasured;

  static Serializer<MutateBestMeasuredMethodEnum> get serializer => _$mutateBestMeasuredMethodEnumSerializer;

  const MutateBestMeasuredMethodEnum._(String name): super(name);

  static BuiltSet<MutateBestMeasuredMethodEnum> get values => _$mutateBestMeasuredMethodEnumValues;
  static MutateBestMeasuredMethodEnum valueOf(String name) => _$mutateBestMeasuredMethodEnumValueOf(name);
}

