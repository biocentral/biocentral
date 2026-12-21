//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'variant_source.g.dart';

class VariantSource extends EnumClass {

  /// Source of the variant. 
  @BuiltValueEnumConst(wireName: r'experimental')
  static const VariantSource experimental = _$experimental;
  /// Source of the variant. 
  @BuiltValueEnumConst(wireName: r'observed')
  static const VariantSource observed = _$observed;
  /// Source of the variant. 
  @BuiltValueEnumConst(wireName: r'predicted')
  static const VariantSource predicted = _$predicted;
  /// Source of the variant. 
  @BuiltValueEnumConst(wireName: r'clinical')
  static const VariantSource clinical = _$clinical;

  static Serializer<VariantSource> get serializer => _$variantSourceSerializer;

  const VariantSource._(String name): super(name);

  static BuiltSet<VariantSource> get values => _$values;
  static VariantSource valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class VariantSourceMixin = Object with _$VariantSourceMixin;

