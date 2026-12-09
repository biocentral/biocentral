// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'per_residue_value_output.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PerResidueValueOutputKindEnum
    _$perResidueValueOutputKindEnum_perResidueValue =
    const PerResidueValueOutputKindEnum._('perResidueValue');

PerResidueValueOutputKindEnum _$perResidueValueOutputKindEnumValueOf(
    String name) {
  switch (name) {
    case 'perResidueValue':
      return _$perResidueValueOutputKindEnum_perResidueValue;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PerResidueValueOutputKindEnum>
    _$perResidueValueOutputKindEnumValues = BuiltSet<
        PerResidueValueOutputKindEnum>(const <PerResidueValueOutputKindEnum>[
  _$perResidueValueOutputKindEnum_perResidueValue,
]);

Serializer<PerResidueValueOutputKindEnum>
    _$perResidueValueOutputKindEnumSerializer =
    _$PerResidueValueOutputKindEnumSerializer();

class _$PerResidueValueOutputKindEnumSerializer
    implements PrimitiveSerializer<PerResidueValueOutputKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'perResidueValue': 'per_residue_value',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'per_residue_value': 'perResidueValue',
  };

  @override
  final Iterable<Type> types = const <Type>[PerResidueValueOutputKindEnum];
  @override
  final String wireName = 'PerResidueValueOutputKindEnum';

  @override
  Object serialize(
          Serializers serializers, PerResidueValueOutputKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PerResidueValueOutputKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PerResidueValueOutputKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PerResidueValueOutput extends PerResidueValueOutput {
  @override
  final PerResidueValueOutputKindEnum kind;
  @override
  final ModelOutputMetaData output;
  @override
  final BuiltList<num> values;

  factory _$PerResidueValueOutput(
          [void Function(PerResidueValueOutputBuilder)? updates]) =>
      (PerResidueValueOutputBuilder()..update(updates))._build();

  _$PerResidueValueOutput._(
      {required this.kind, required this.output, required this.values})
      : super._();
  @override
  PerResidueValueOutput rebuild(
          void Function(PerResidueValueOutputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PerResidueValueOutputBuilder toBuilder() =>
      PerResidueValueOutputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PerResidueValueOutput &&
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
    return (newBuiltValueToStringHelper(r'PerResidueValueOutput')
          ..add('kind', kind)
          ..add('output', output)
          ..add('values', values))
        .toString();
  }
}

class PerResidueValueOutputBuilder
    implements Builder<PerResidueValueOutput, PerResidueValueOutputBuilder> {
  _$PerResidueValueOutput? _$v;

  PerResidueValueOutputKindEnum? _kind;
  PerResidueValueOutputKindEnum? get kind => _$this._kind;
  set kind(PerResidueValueOutputKindEnum? kind) => _$this._kind = kind;

  ModelOutputMetaDataBuilder? _output;
  ModelOutputMetaDataBuilder get output =>
      _$this._output ??= ModelOutputMetaDataBuilder();
  set output(ModelOutputMetaDataBuilder? output) => _$this._output = output;

  ListBuilder<num>? _values;
  ListBuilder<num> get values => _$this._values ??= ListBuilder<num>();
  set values(ListBuilder<num>? values) => _$this._values = values;

  PerResidueValueOutputBuilder() {
    PerResidueValueOutput._defaults(this);
  }

  PerResidueValueOutputBuilder get _$this {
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
  void replace(PerResidueValueOutput other) {
    _$v = other as _$PerResidueValueOutput;
  }

  @override
  void update(void Function(PerResidueValueOutputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PerResidueValueOutput build() => _build();

  _$PerResidueValueOutput _build() {
    _$PerResidueValueOutput _$result;
    try {
      _$result = _$v ??
          _$PerResidueValueOutput._(
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'PerResidueValueOutput', 'kind'),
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
            r'PerResidueValueOutput', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
