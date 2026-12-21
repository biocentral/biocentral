//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'variant_effect.g.dart';

class VariantEffect extends EnumClass {

  @BuiltValueEnumConst(wireName: r'detrimental')
  static const VariantEffect detrimental = _$detrimental;
  @BuiltValueEnumConst(wireName: r'neutral')
  static const VariantEffect neutral = _$neutral;
  @BuiltValueEnumConst(wireName: r'beneficial')
  static const VariantEffect beneficial = _$beneficial;
  @BuiltValueEnumConst(wireName: r'pathogenic')
  static const VariantEffect pathogenic = _$pathogenic;
  @BuiltValueEnumConst(wireName: r'likely pathogenic')
  static const VariantEffect likelyPathogenic = _$likelyPathogenic;
  @BuiltValueEnumConst(wireName: r'uncertain significance (VUS)')
  static const VariantEffect uncertainSignificanceLeftParenthesisVUSRightParenthesis = _$uncertainSignificanceLeftParenthesisVUSRightParenthesis;
  @BuiltValueEnumConst(wireName: r'likely benign')
  static const VariantEffect likelyBenign = _$likelyBenign;
  @BuiltValueEnumConst(wireName: r'benign')
  static const VariantEffect benign = _$benign;
  @BuiltValueEnumConst(wireName: r'unknown')
  static const VariantEffect unknown = _$unknown;

  static Serializer<VariantEffect> get serializer => _$variantEffectSerializer;

  const VariantEffect._(String name): super(name);

  static BuiltSet<VariantEffect> get values => _$values;
  static VariantEffect valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class VariantEffectMixin = Object with _$VariantEffectMixin;

