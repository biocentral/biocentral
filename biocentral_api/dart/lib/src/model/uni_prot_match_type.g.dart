// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uni_prot_match_type.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UniProtMatchType _$accession = const UniProtMatchType._('accession');
const UniProtMatchType _$sequenceHash =
    const UniProtMatchType._('sequenceHash');

UniProtMatchType _$valueOf(String name) {
  switch (name) {
    case 'accession':
      return _$accession;
    case 'sequenceHash':
      return _$sequenceHash;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UniProtMatchType> _$values =
    BuiltSet<UniProtMatchType>(const <UniProtMatchType>[
  _$accession,
  _$sequenceHash,
]);

class _$UniProtMatchTypeMeta {
  const _$UniProtMatchTypeMeta();
  UniProtMatchType get accession => _$accession;
  UniProtMatchType get sequenceHash => _$sequenceHash;
  UniProtMatchType valueOf(String name) => _$valueOf(name);
  BuiltSet<UniProtMatchType> get values => _$values;
}

mixin _$UniProtMatchTypeMixin {
  // ignore: non_constant_identifier_names
  _$UniProtMatchTypeMeta get UniProtMatchType => const _$UniProtMatchTypeMeta();
}

Serializer<UniProtMatchType> _$uniProtMatchTypeSerializer =
    _$UniProtMatchTypeSerializer();

class _$UniProtMatchTypeSerializer
    implements PrimitiveSerializer<UniProtMatchType> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'accession': 'accession',
    'sequenceHash': 'sequence_hash',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'accession': 'accession',
    'sequence_hash': 'sequenceHash',
  };

  @override
  final Iterable<Type> types = const <Type>[UniProtMatchType];
  @override
  final String wireName = 'UniProtMatchType';

  @override
  Object serialize(Serializers serializers, UniProtMatchType object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UniProtMatchType deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UniProtMatchType.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
