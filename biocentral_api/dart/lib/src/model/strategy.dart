//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/mutate_best_measured.dart';
import 'package:biocentral_api/src/model/substitution_depth.dart';
import 'package:biocentral_api/src/model/draw_from_pool.dart';
import 'package:biocentral_api/src/model/mutate_base_sequences.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/one_of.dart';

part 'strategy.g.dart';

/// Strategy
///
/// Properties:
/// * [method] 
/// * [substitutionDepth] 
/// * [topK] - Number of best variants to mutate, all if omitted
@BuiltValue()
abstract class Strategy implements Built<Strategy, StrategyBuilder> {
  /// One Of [DrawFromPool], [MutateBaseSequences], [MutateBestMeasured]
  OneOf get oneOf;

  static const String discriminatorFieldName = r'method';

  static const Map<String, Type> discriminatorMapping = {
    r'draw_from_pool': DrawFromPool,
    r'mutate_base_sequences': MutateBaseSequences,
    r'mutate_best_measured': MutateBestMeasured,
  };

  Strategy._();

  factory Strategy([void updates(StrategyBuilder b)]) = _$Strategy;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StrategyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Strategy> get serializer => _$StrategySerializer();
}

extension StrategyDiscriminatorExt on Strategy {
    String? get discriminatorValue {
        if (this is DrawFromPool) {
            return r'draw_from_pool';
        }
        if (this is MutateBaseSequences) {
            return r'mutate_base_sequences';
        }
        if (this is MutateBestMeasured) {
            return r'mutate_best_measured';
        }
        return null;
    }
}
extension StrategyBuilderDiscriminatorExt on StrategyBuilder {
    String? get discriminatorValue {
        if (this is DrawFromPoolBuilder) {
            return r'draw_from_pool';
        }
        if (this is MutateBaseSequencesBuilder) {
            return r'mutate_base_sequences';
        }
        if (this is MutateBestMeasuredBuilder) {
            return r'mutate_best_measured';
        }
        return null;
    }
}

class _$StrategySerializer implements PrimitiveSerializer<Strategy> {
  @override
  final Iterable<Type> types = const [Strategy, _$Strategy];

  @override
  final String wireName = r'Strategy';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Strategy object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    Strategy object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final oneOf = object.oneOf;
    return serializers.serialize(oneOf.value, specifiedType: FullType(oneOf.valueType))!;
  }

  @override
  Strategy deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StrategyBuilder();
    Object? oneOfDataSrc;
    final serializedList = (serialized as Iterable<Object?>).toList();
    final discIndex = serializedList.indexOf(Strategy.discriminatorFieldName) + 1;
    final discValue = serializers.deserialize(serializedList[discIndex], specifiedType: FullType(String)) as String;
    oneOfDataSrc = serialized;
    final oneOfTypes = [DrawFromPool, MutateBaseSequences, MutateBestMeasured, ];
    Object oneOfResult;
    Type oneOfType;
    switch (discValue) {
      case r'draw_from_pool':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(DrawFromPool),
        ) as DrawFromPool;
        oneOfType = DrawFromPool;
        break;
      case r'mutate_base_sequences':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(MutateBaseSequences),
        ) as MutateBaseSequences;
        oneOfType = MutateBaseSequences;
        break;
      case r'mutate_best_measured':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(MutateBestMeasured),
        ) as MutateBestMeasured;
        oneOfType = MutateBestMeasured;
        break;
      default:
        throw UnsupportedError("Couldn't deserialize oneOf for the discriminator value: ${discValue}");
    }
    result.oneOf = OneOfDynamic(typeIndex: oneOfTypes.indexOf(oneOfType), types: oneOfTypes, value: oneOfResult);
    return result.build();
  }
}

class StrategyMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mutate_best_measured')
  static const StrategyMethodEnum mutateBestMeasured = _$strategyMethodEnum_mutateBestMeasured;

  static Serializer<StrategyMethodEnum> get serializer => _$strategyMethodEnumSerializer;

  const StrategyMethodEnum._(String name): super(name);

  static BuiltSet<StrategyMethodEnum> get values => _$strategyMethodEnumValues;
  static StrategyMethodEnum valueOf(String name) => _$strategyMethodEnumValueOf(name);
}

