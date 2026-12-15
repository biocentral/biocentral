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

part 'mutation_generation_strategy.g.dart';

/// How the candidates to score are picked. Mutating strategies draw their substitutions within the design space of the campaign.
///
/// Properties:
/// * [method] 
/// * [substitutionDepth] 
/// * [topK] - Number of best variants to mutate, all if omitted
@BuiltValue()
abstract class MutationGenerationStrategy implements Built<MutationGenerationStrategy, MutationGenerationStrategyBuilder> {
  /// One Of [DrawFromPool], [MutateBaseSequences], [MutateBestMeasured]
  OneOf get oneOf;

  static const String discriminatorFieldName = r'method';

  static const Map<String, Type> discriminatorMapping = {
    r'draw_from_pool': DrawFromPool,
    r'mutate_base_sequences': MutateBaseSequences,
    r'mutate_best_measured': MutateBestMeasured,
  };

  MutationGenerationStrategy._();

  factory MutationGenerationStrategy([void updates(MutationGenerationStrategyBuilder b)]) = _$MutationGenerationStrategy;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MutationGenerationStrategyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MutationGenerationStrategy> get serializer => _$MutationGenerationStrategySerializer();
}

extension MutationGenerationStrategyDiscriminatorExt on MutationGenerationStrategy {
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
extension MutationGenerationStrategyBuilderDiscriminatorExt on MutationGenerationStrategyBuilder {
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

class _$MutationGenerationStrategySerializer implements PrimitiveSerializer<MutationGenerationStrategy> {
  @override
  final Iterable<Type> types = const [MutationGenerationStrategy, _$MutationGenerationStrategy];

  @override
  final String wireName = r'MutationGenerationStrategy';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MutationGenerationStrategy object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    MutationGenerationStrategy object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final oneOf = object.oneOf;
    return serializers.serialize(oneOf.value, specifiedType: FullType(oneOf.valueType))!;
  }

  @override
  MutationGenerationStrategy deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MutationGenerationStrategyBuilder();
    Object? oneOfDataSrc;
    final serializedList = (serialized as Iterable<Object?>).toList();
    final discIndex = serializedList.indexOf(MutationGenerationStrategy.discriminatorFieldName) + 1;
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

class MutationGenerationStrategyMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mutate_best_measured')
  static const MutationGenerationStrategyMethodEnum mutateBestMeasured = _$mutationGenerationStrategyMethodEnum_mutateBestMeasured;

  static Serializer<MutationGenerationStrategyMethodEnum> get serializer => _$mutationGenerationStrategyMethodEnumSerializer;

  const MutationGenerationStrategyMethodEnum._(String name): super(name);

  static BuiltSet<MutationGenerationStrategyMethodEnum> get values => _$mutationGenerationStrategyMethodEnumValues;
  static MutationGenerationStrategyMethodEnum valueOf(String name) => _$mutationGenerationStrategyMethodEnumValueOf(name);
}

