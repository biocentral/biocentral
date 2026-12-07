//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/per_residue_class_output.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'binding_result.g.dart';

/// BindEmbed
///
/// Properties:
/// * [metal] 
/// * [nucleic] 
/// * [small] 
@BuiltValue()
abstract class BindingResult implements Built<BindingResult, BindingResultBuilder> {
  @BuiltValueField(wireName: r'metal')
  PerResidueClassOutput get metal;

  @BuiltValueField(wireName: r'nucleic')
  PerResidueClassOutput get nucleic;

  @BuiltValueField(wireName: r'small')
  PerResidueClassOutput get small;

  BindingResult._();

  factory BindingResult([void updates(BindingResultBuilder b)]) = _$BindingResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BindingResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BindingResult> get serializer => _$BindingResultSerializer();
}

class _$BindingResultSerializer implements PrimitiveSerializer<BindingResult> {
  @override
  final Iterable<Type> types = const [BindingResult, _$BindingResult];

  @override
  final String wireName = r'BindingResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BindingResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'metal';
    yield serializers.serialize(
      object.metal,
      specifiedType: const FullType(PerResidueClassOutput),
    );
    yield r'nucleic';
    yield serializers.serialize(
      object.nucleic,
      specifiedType: const FullType(PerResidueClassOutput),
    );
    yield r'small';
    yield serializers.serialize(
      object.small,
      specifiedType: const FullType(PerResidueClassOutput),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BindingResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BindingResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'metal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerResidueClassOutput),
          ) as PerResidueClassOutput;
          result.metal.replace(valueDes);
          break;
        case r'nucleic':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerResidueClassOutput),
          ) as PerResidueClassOutput;
          result.nucleic.replace(valueDes);
          break;
        case r'small':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerResidueClassOutput),
          ) as PerResidueClassOutput;
          result.small.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BindingResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BindingResultBuilder();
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

