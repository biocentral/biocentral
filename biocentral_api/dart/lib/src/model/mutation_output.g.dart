// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mutation_output.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MutationOutputKindEnum _$mutationOutputKindEnum_mutation =
    const MutationOutputKindEnum._('mutation');

MutationOutputKindEnum _$mutationOutputKindEnumValueOf(String name) {
  switch (name) {
    case 'mutation':
      return _$mutationOutputKindEnum_mutation;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MutationOutputKindEnum> _$mutationOutputKindEnumValues =
    BuiltSet<MutationOutputKindEnum>(const <MutationOutputKindEnum>[
  _$mutationOutputKindEnum_mutation,
]);

Serializer<MutationOutputKindEnum> _$mutationOutputKindEnumSerializer =
    _$MutationOutputKindEnumSerializer();

class _$MutationOutputKindEnumSerializer
    implements PrimitiveSerializer<MutationOutputKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'mutation': 'mutation',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'mutation': 'mutation',
  };

  @override
  final Iterable<Type> types = const <Type>[MutationOutputKindEnum];
  @override
  final String wireName = 'MutationOutputKindEnum';

  @override
  Object serialize(Serializers serializers, MutationOutputKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MutationOutputKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MutationOutputKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MutationOutput extends MutationOutput {
  @override
  final MutationOutputKindEnum kind;
  @override
  final ModelOutputMetaData output;
  @override
  final BuiltList<MutationScore> values;

  factory _$MutationOutput([void Function(MutationOutputBuilder)? updates]) =>
      (MutationOutputBuilder()..update(updates))._build();

  _$MutationOutput._(
      {required this.kind, required this.output, required this.values})
      : super._();
  @override
  MutationOutput rebuild(void Function(MutationOutputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MutationOutputBuilder toBuilder() => MutationOutputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MutationOutput &&
        kind == other.kind &&
        output == other.output &&
        values == other.values;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, output.hashCode);
    _$hash = $jc(_$hash, values.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MutationOutput')
          ..add('kind', kind)
          ..add('output', output)
          ..add('values', values))
        .toString();
  }
}

class MutationOutputBuilder
    implements Builder<MutationOutput, MutationOutputBuilder> {
  _$MutationOutput? _$v;

  MutationOutputKindEnum? _kind;
  MutationOutputKindEnum? get kind => _$this._kind;
  set kind(MutationOutputKindEnum? kind) => _$this._kind = kind;

  ModelOutputMetaDataBuilder? _output;
  ModelOutputMetaDataBuilder get output =>
      _$this._output ??= ModelOutputMetaDataBuilder();
  set output(ModelOutputMetaDataBuilder? output) => _$this._output = output;

  ListBuilder<MutationScore>? _values;
  ListBuilder<MutationScore> get values =>
      _$this._values ??= ListBuilder<MutationScore>();
  set values(ListBuilder<MutationScore>? values) => _$this._values = values;

  MutationOutputBuilder() {
    MutationOutput._defaults(this);
  }

  MutationOutputBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _output = $v.output.toBuilder();
      _values = $v.values.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MutationOutput other) {
    _$v = other as _$MutationOutput;
  }

  @override
  void update(void Function(MutationOutputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MutationOutput build() => _build();

  _$MutationOutput _build() {
    _$MutationOutput _$result;
    try {
      _$result = _$v ??
          _$MutationOutput._(
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'MutationOutput', 'kind'),
            output: output.build(),
            values: values.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'output';
        output.build();
        _$failedField = 'values';
        values.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MutationOutput', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
