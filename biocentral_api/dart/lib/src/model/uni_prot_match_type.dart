//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'uni_prot_match_type.g.dart';

class UniProtMatchType extends EnumClass {

  @BuiltValueEnumConst(wireName: r'accession')
  static const UniProtMatchType accession = _$accession;
  @BuiltValueEnumConst(wireName: r'sequence_hash')
  static const UniProtMatchType sequenceHash = _$sequenceHash;

  static Serializer<UniProtMatchType> get serializer => _$uniProtMatchTypeSerializer;

  const UniProtMatchType._(String name): super(name);

  static BuiltSet<UniProtMatchType> get values => _$values;
  static UniProtMatchType valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class UniProtMatchTypeMixin = Object with _$UniProtMatchTypeMixin;

