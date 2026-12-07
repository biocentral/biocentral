//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'extinction_coefficient.g.dart';

/// ExtinctionCoefficient
///
/// Properties:
/// * [coefficient] - Extinction coefficient in M-1 cm-1 at 280 nm, measured in water
/// * [abs01Percent] - Absorbance of a 0.1% (1 g/l) solution
@BuiltValue()
abstract class ExtinctionCoefficient implements Built<ExtinctionCoefficient, ExtinctionCoefficientBuilder> {
  /// Extinction coefficient in M-1 cm-1 at 280 nm, measured in water
  @BuiltValueField(wireName: r'coefficient')
  num get coefficient;

  /// Absorbance of a 0.1% (1 g/l) solution
  @BuiltValueField(wireName: r'abs_01_percent')
  num get abs01Percent;

  ExtinctionCoefficient._();

  factory ExtinctionCoefficient([void updates(ExtinctionCoefficientBuilder b)]) = _$ExtinctionCoefficient;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ExtinctionCoefficientBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ExtinctionCoefficient> get serializer => _$ExtinctionCoefficientSerializer();
}

class _$ExtinctionCoefficientSerializer implements PrimitiveSerializer<ExtinctionCoefficient> {
  @override
  final Iterable<Type> types = const [ExtinctionCoefficient, _$ExtinctionCoefficient];

  @override
  final String wireName = r'ExtinctionCoefficient';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ExtinctionCoefficient object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'coefficient';
    yield serializers.serialize(
      object.coefficient,
      specifiedType: const FullType(num),
    );
    yield r'abs_01_percent';
    yield serializers.serialize(
      object.abs01Percent,
      specifiedType: const FullType(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ExtinctionCoefficient object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ExtinctionCoefficientBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'coefficient':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.coefficient = valueDes;
          break;
        case r'abs_01_percent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.abs01Percent = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ExtinctionCoefficient deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ExtinctionCoefficientBuilder();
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

