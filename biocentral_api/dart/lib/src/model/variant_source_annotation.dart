//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/variant_source.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'variant_source_annotation.g.dart';

/// Annotation of the source of the variant. 
///
/// Properties:
/// * [source_] - Source of the annotation
/// * [score] - Certainty of the derived annotation (0 - 1: 1 is most certain)
@BuiltValue()
abstract class VariantSourceAnnotation implements Built<VariantSourceAnnotation, VariantSourceAnnotationBuilder> {
  /// Source of the annotation
  @BuiltValueField(wireName: r'source')
  VariantSource get source_;
  // enum source_Enum {  experimental,  observed,  predicted,  clinical,  };

  /// Certainty of the derived annotation (0 - 1: 1 is most certain)
  @BuiltValueField(wireName: r'score')
  num get score;

  VariantSourceAnnotation._();

  factory VariantSourceAnnotation([void updates(VariantSourceAnnotationBuilder b)]) = _$VariantSourceAnnotation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(VariantSourceAnnotationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<VariantSourceAnnotation> get serializer => _$VariantSourceAnnotationSerializer();
}

class _$VariantSourceAnnotationSerializer implements PrimitiveSerializer<VariantSourceAnnotation> {
  @override
  final Iterable<Type> types = const [VariantSourceAnnotation, _$VariantSourceAnnotation];

  @override
  final String wireName = r'VariantSourceAnnotation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    VariantSourceAnnotation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'source';
    yield serializers.serialize(
      object.source_,
      specifiedType: const FullType(VariantSource),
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
    VariantSourceAnnotation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required VariantSourceAnnotationBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(VariantSource),
          ) as VariantSource;
          result.source_ = valueDes;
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
  VariantSourceAnnotation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = VariantSourceAnnotationBuilder();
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

