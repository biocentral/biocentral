//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/variant_effect.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'variant_effect_annotation.g.dart';

/// VariantEffectAnnotation
///
/// Properties:
/// * [effect] - Derived effect of the variant
/// * [score] - Certainty of the derived annotation (0 - 1: 1 is most certain)
@BuiltValue()
abstract class VariantEffectAnnotation implements Built<VariantEffectAnnotation, VariantEffectAnnotationBuilder> {
  /// Derived effect of the variant
  @BuiltValueField(wireName: r'effect')
  VariantEffect get effect;
  // enum effectEnum {  detrimental,  neutral,  beneficial,  pathogenic,  likely pathogenic,  uncertain significance (VUS),  likely benign,  benign,  unknown,  };

  /// Certainty of the derived annotation (0 - 1: 1 is most certain)
  @BuiltValueField(wireName: r'score')
  num get score;

  VariantEffectAnnotation._();

  factory VariantEffectAnnotation([void updates(VariantEffectAnnotationBuilder b)]) = _$VariantEffectAnnotation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(VariantEffectAnnotationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<VariantEffectAnnotation> get serializer => _$VariantEffectAnnotationSerializer();
}

class _$VariantEffectAnnotationSerializer implements PrimitiveSerializer<VariantEffectAnnotation> {
  @override
  final Iterable<Type> types = const [VariantEffectAnnotation, _$VariantEffectAnnotation];

  @override
  final String wireName = r'VariantEffectAnnotation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    VariantEffectAnnotation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'effect';
    yield serializers.serialize(
      object.effect,
      specifiedType: const FullType(VariantEffect),
    );
    yield r'score';
    yield serializers.serialize(
      object.score,
      specifiedType: const FullType(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    VariantEffectAnnotation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required VariantEffectAnnotationBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'effect':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(VariantEffect),
          ) as VariantEffect;
          result.effect = valueDes;
          break;
        case r'score':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.score = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  VariantEffectAnnotation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = VariantEffectAnnotationBuilder();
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

