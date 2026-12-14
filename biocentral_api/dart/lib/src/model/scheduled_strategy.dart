//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/strategy.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scheduled_strategy.g.dart';

/// A mutation generation strategy and the first round it applies to.
///
/// Properties:
/// * [fromRound] - First round the strategy applies to
/// * [strategy] 
@BuiltValue()
abstract class ScheduledStrategy implements Built<ScheduledStrategy, ScheduledStrategyBuilder> {
  /// First round the strategy applies to
  @BuiltValueField(wireName: r'from_round')
  int get fromRound;

  @BuiltValueField(wireName: r'strategy')
  Strategy get strategy;

  ScheduledStrategy._();

  factory ScheduledStrategy([void updates(ScheduledStrategyBuilder b)]) = _$ScheduledStrategy;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ScheduledStrategyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ScheduledStrategy> get serializer => _$ScheduledStrategySerializer();
}

class _$ScheduledStrategySerializer implements PrimitiveSerializer<ScheduledStrategy> {
  @override
  final Iterable<Type> types = const [ScheduledStrategy, _$ScheduledStrategy];

  @override
  final String wireName = r'ScheduledStrategy';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ScheduledStrategy object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'from_round';
    yield serializers.serialize(
      object.fromRound,
      specifiedType: const FullType(int),
    );
    yield r'strategy';
    yield serializers.serialize(
      object.strategy,
      specifiedType: const FullType(Strategy),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ScheduledStrategy object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ScheduledStrategyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'from_round':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.fromRound = valueDes;
          break;
        case r'strategy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Strategy),
          ) as Strategy;
          result.strategy.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ScheduledStrategy deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ScheduledStrategyBuilder();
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

