//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/fixed_depth.dart';
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/poisson_depth.dart';
import 'package:biocentral_api/src/model/uniform_depth.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/one_of.dart';

part 'substitution_depth.g.dart';

/// Distribution of the substitutions each candidate carries against its base
///
/// Properties:
/// * [method] 
/// * [depth] - Substitutions per candidate
/// * [minDepth] 
/// * [maxDepth] 
/// * [mean] - Mean of the untruncated distribution
@BuiltValue()
abstract class SubstitutionDepth implements Built<SubstitutionDepth, SubstitutionDepthBuilder> {
  /// One Of [FixedDepth], [PoissonDepth], [UniformDepth]
  OneOf get oneOf;

  static const String discriminatorFieldName = r'method';

  static const Map<String, Type> discriminatorMapping = {
    r'fixed': FixedDepth,
    r'poisson': PoissonDepth,
    r'uniform': UniformDepth,
  };

  SubstitutionDepth._();

  factory SubstitutionDepth([void updates(SubstitutionDepthBuilder b)]) = _$SubstitutionDepth;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SubstitutionDepthBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SubstitutionDepth> get serializer => _$SubstitutionDepthSerializer();
}

extension SubstitutionDepthDiscriminatorExt on SubstitutionDepth {
    String? get discriminatorValue {
        if (this is FixedDepth) {
            return r'fixed';
        }
        if (this is PoissonDepth) {
            return r'poisson';
        }
        if (this is UniformDepth) {
            return r'uniform';
        }
        return null;
    }
}
extension SubstitutionDepthBuilderDiscriminatorExt on SubstitutionDepthBuilder {
    String? get discriminatorValue {
        if (this is FixedDepthBuilder) {
            return r'fixed';
        }
        if (this is PoissonDepthBuilder) {
            return r'poisson';
        }
        if (this is UniformDepthBuilder) {
            return r'uniform';
        }
        return null;
    }
}

class _$SubstitutionDepthSerializer implements PrimitiveSerializer<SubstitutionDepth> {
  @override
  final Iterable<Type> types = const [SubstitutionDepth, _$SubstitutionDepth];

  @override
  final String wireName = r'SubstitutionDepth';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SubstitutionDepth object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
  }

  @override
  Object serialize(
    Serializers serializers,
    SubstitutionDepth object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final oneOf = object.oneOf;
    return serializers.serialize(oneOf.value, specifiedType: FullType(oneOf.valueType))!;
  }

  @override
  SubstitutionDepth deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SubstitutionDepthBuilder();
    Object? oneOfDataSrc;
    final serializedList = (serialized as Iterable<Object?>).toList();
    final discIndex = serializedList.indexOf(SubstitutionDepth.discriminatorFieldName) + 1;
    final discValue = serializers.deserialize(serializedList[discIndex], specifiedType: FullType(String)) as String;
    oneOfDataSrc = serialized;
    final oneOfTypes = [FixedDepth, PoissonDepth, UniformDepth, ];
    Object oneOfResult;
    Type oneOfType;
    switch (discValue) {
      case r'fixed':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(FixedDepth),
        ) as FixedDepth;
        oneOfType = FixedDepth;
        break;
      case r'poisson':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(PoissonDepth),
        ) as PoissonDepth;
        oneOfType = PoissonDepth;
        break;
      case r'uniform':
        oneOfResult = serializers.deserialize(
          oneOfDataSrc,
          specifiedType: FullType(UniformDepth),
        ) as UniformDepth;
        oneOfType = UniformDepth;
        break;
      default:
        throw UnsupportedError("Couldn't deserialize oneOf for the discriminator value: ${discValue}");
    }
    result.oneOf = OneOfDynamic(typeIndex: oneOfTypes.indexOf(oneOfType), types: oneOfTypes, value: oneOfResult);
    return result.build();
  }
}

class SubstitutionDepthMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'poisson')
  static const SubstitutionDepthMethodEnum poisson = _$substitutionDepthMethodEnum_poisson;

  static Serializer<SubstitutionDepthMethodEnum> get serializer => _$substitutionDepthMethodEnumSerializer;

  const SubstitutionDepthMethodEnum._(String name): super(name);

  static BuiltSet<SubstitutionDepthMethodEnum> get values => _$substitutionDepthMethodEnumValues;
  static SubstitutionDepthMethodEnum valueOf(String name) => _$substitutionDepthMethodEnumValueOf(name);
}

