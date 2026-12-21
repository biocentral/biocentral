//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/variant_effect_annotation.dart';
import 'package:biocentral_api/src/model/variant.dart';
import 'package:biocentral_api/src/model/variant_source_annotation.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'annotated_variant.g.dart';

/// Variant annotated with comment, (derived) effect and source, but without a score. 
///
/// Properties:
/// * [variant] - The variant being annotated
/// * [comment] - Plain text comment about the variant
/// * [effectAnnotation] - Derived effect of the variant
/// * [sourceAnnotation] - Source of the annotation
@BuiltValue()
abstract class AnnotatedVariant implements Built<AnnotatedVariant, AnnotatedVariantBuilder> {
  /// The variant being annotated
  @BuiltValueField(wireName: r'variant')
  Variant get variant;

  /// Plain text comment about the variant
  @BuiltValueField(wireName: r'comment')
  String get comment;

  /// Derived effect of the variant
  @BuiltValueField(wireName: r'effect_annotation')
  VariantEffectAnnotation get effectAnnotation;

  /// Source of the annotation
  @BuiltValueField(wireName: r'source_annotation')
  VariantSourceAnnotation get sourceAnnotation;

  AnnotatedVariant._();

  factory AnnotatedVariant([void updates(AnnotatedVariantBuilder b)]) = _$AnnotatedVariant;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AnnotatedVariantBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AnnotatedVariant> get serializer => _$AnnotatedVariantSerializer();
}

class _$AnnotatedVariantSerializer implements PrimitiveSerializer<AnnotatedVariant> {
  @override
  final Iterable<Type> types = const [AnnotatedVariant, _$AnnotatedVariant];

  @override
  final String wireName = r'AnnotatedVariant';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AnnotatedVariant object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'variant';
    yield serializers.serialize(
      object.variant,
      specifiedType: const FullType(Variant),
    );
    yield r'comment';
    yield serializers.serialize(
      object.comment,
      specifiedType: const FullType(String),
    );
    yield r'effect_annotation';
    yield serializers.serialize(
      object.effectAnnotation,
      specifiedType: const FullType(VariantEffectAnnotation),
    );
    yield r'source_annotation';
    yield serializers.serialize(
      object.sourceAnnotation,
      specifiedType: const FullType(VariantSourceAnnotation),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AnnotatedVariant object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AnnotatedVariantBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'variant':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Variant),
          ) as Variant;
          result.variant.replace(valueDes);
          break;
        case r'comment':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.comment = valueDes;
          break;
        case r'effect_annotation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(VariantEffectAnnotation),
          ) as VariantEffectAnnotation;
          result.effectAnnotation.replace(valueDes);
          break;
        case r'source_annotation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(VariantSourceAnnotation),
          ) as VariantSourceAnnotation;
          result.sourceAnnotation.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AnnotatedVariant deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AnnotatedVariantBuilder();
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

