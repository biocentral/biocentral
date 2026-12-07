//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/per_residue_class_output.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'secondary_structure_result.g.dart';

/// ProtT5SecondaryStructure
///
/// Properties:
/// * [d3] - 3-state secondary structure (d3_Yhat)
/// * [d8] - 8-state DSSP secondary structure (d8_Yhat)
@BuiltValue()
abstract class SecondaryStructureResult implements Built<SecondaryStructureResult, SecondaryStructureResultBuilder> {
  /// 3-state secondary structure (d3_Yhat)
  @BuiltValueField(wireName: r'd3')
  PerResidueClassOutput get d3;

  /// 8-state DSSP secondary structure (d8_Yhat)
  @BuiltValueField(wireName: r'd8')
  PerResidueClassOutput get d8;

  SecondaryStructureResult._();

  factory SecondaryStructureResult([void updates(SecondaryStructureResultBuilder b)]) = _$SecondaryStructureResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SecondaryStructureResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SecondaryStructureResult> get serializer => _$SecondaryStructureResultSerializer();
}

class _$SecondaryStructureResultSerializer implements PrimitiveSerializer<SecondaryStructureResult> {
  @override
  final Iterable<Type> types = const [SecondaryStructureResult, _$SecondaryStructureResult];

  @override
  final String wireName = r'SecondaryStructureResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SecondaryStructureResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'd3';
    yield serializers.serialize(
      object.d3,
      specifiedType: const FullType(PerResidueClassOutput),
    );
    yield r'd8';
    yield serializers.serialize(
      object.d8,
      specifiedType: const FullType(PerResidueClassOutput),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SecondaryStructureResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SecondaryStructureResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'd3':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerResidueClassOutput),
          ) as PerResidueClassOutput;
          result.d3.replace(valueDes);
          break;
        case r'd8':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerResidueClassOutput),
          ) as PerResidueClassOutput;
          result.d8.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SecondaryStructureResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SecondaryStructureResultBuilder();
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

