// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mutate_base_sequences.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MutateBaseSequencesMethodEnum
    _$mutateBaseSequencesMethodEnum_mutateBaseSequences =
    const MutateBaseSequencesMethodEnum._('mutateBaseSequences');

MutateBaseSequencesMethodEnum _$mutateBaseSequencesMethodEnumValueOf(
    String name) {
  switch (name) {
    case 'mutateBaseSequences':
      return _$mutateBaseSequencesMethodEnum_mutateBaseSequences;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MutateBaseSequencesMethodEnum>
    _$mutateBaseSequencesMethodEnumValues = BuiltSet<
        MutateBaseSequencesMethodEnum>(const <MutateBaseSequencesMethodEnum>[
  _$mutateBaseSequencesMethodEnum_mutateBaseSequences,
]);

Serializer<MutateBaseSequencesMethodEnum>
    _$mutateBaseSequencesMethodEnumSerializer =
    _$MutateBaseSequencesMethodEnumSerializer();

class _$MutateBaseSequencesMethodEnumSerializer
    implements PrimitiveSerializer<MutateBaseSequencesMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'mutateBaseSequences': 'mutate_base_sequences',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'mutate_base_sequences': 'mutateBaseSequences',
  };

  @override
  final Iterable<Type> types = const <Type>[MutateBaseSequencesMethodEnum];
  @override
  final String wireName = 'MutateBaseSequencesMethodEnum';

  @override
  Object serialize(
          Serializers serializers, MutateBaseSequencesMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MutateBaseSequencesMethodEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MutateBaseSequencesMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MutateBaseSequences extends MutateBaseSequences {
  @override
  final SubstitutionDepth? substitutionDepth;
  @override
  final MutateBaseSequencesMethodEnum? method;

  factory _$MutateBaseSequences(
          [void Function(MutateBaseSequencesBuilder)? updates]) =>
      (MutateBaseSequencesBuilder()..update(updates))._build();

  _$MutateBaseSequences._({this.substitutionDepth, this.method}) : super._();
  @override
  MutateBaseSequences rebuild(
          void Function(MutateBaseSequencesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MutateBaseSequencesBuilder toBuilder() =>
      MutateBaseSequencesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MutateBaseSequences &&
        substitutionDepth == other.substitutionDepth &&
        method == other.method;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, substitutionDepth.hashCode);
    _$hash = $jc(_$hash, method.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MutateBaseSequences')
          ..add('substitutionDepth', substitutionDepth)
          ..add('method', method))
        .toString();
  }
}

class MutateBaseSequencesBuilder
    implements Builder<MutateBaseSequences, MutateBaseSequencesBuilder> {
  _$MutateBaseSequences? _$v;

  SubstitutionDepthBuilder? _substitutionDepth;
  SubstitutionDepthBuilder get substitutionDepth =>
      _$this._substitutionDepth ??= SubstitutionDepthBuilder();
  set substitutionDepth(SubstitutionDepthBuilder? substitutionDepth) =>
      _$this._substitutionDepth = substitutionDepth;

  MutateBaseSequencesMethodEnum? _method;
  MutateBaseSequencesMethodEnum? get method => _$this._method;
  set method(MutateBaseSequencesMethodEnum? method) => _$this._method = method;

  MutateBaseSequencesBuilder() {
    MutateBaseSequences._defaults(this);
  }

  MutateBaseSequencesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _substitutionDepth = $v.substitutionDepth?.toBuilder();
      _method = $v.method;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MutateBaseSequences other) {
    _$v = other as _$MutateBaseSequences;
  }

  @override
  void update(void Function(MutateBaseSequencesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MutateBaseSequences build() => _build();

  _$MutateBaseSequences _build() {
    _$MutateBaseSequences _$result;
    try {
      _$result = _$v ??
          _$MutateBaseSequences._(
            substitutionDepth: _substitutionDepth?.build(),
            method: method,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'substitutionDepth';
        _substitutionDepth?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MutateBaseSequences', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
