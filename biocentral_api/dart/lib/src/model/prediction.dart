//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'dart:core';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'prediction.g.dart';

/// Predicted value
@BuiltValue()
abstract class Prediction implements Built<Prediction, PredictionBuilder> {
  /// Any Of [BuiltList<JsonObject>], [String], [num]
  AnyOf get anyOf;

  Prediction._();

  factory Prediction([void updates(PredictionBuilder b)]) = _$Prediction;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PredictionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Prediction> get serializer => _$PredictionSerializer();
}

class _$PredictionSerializer implements PrimitiveSerializer<Prediction> {
  @override
  final Iterable<Type> types = const [Prediction, _$Prediction];

  @override
  final String wireName = r'Prediction';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Prediction object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    Prediction object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf, specifiedType: FullType(AnyOf, anyOf.valueTypes.map((type) => FullType(type)).toList()))!;
  }

  @override
  Prediction deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PredictionBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [FullType(String), FullType(num), FullType(BuiltList, [FullType.nullable(JsonObject)]), ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc, specifiedType: targetType) as AnyOf;
    return result.build();
  }
}

