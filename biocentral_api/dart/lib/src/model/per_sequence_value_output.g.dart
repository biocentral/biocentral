// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'per_sequence_value_output.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PerSequenceValueOutputKindEnum
    _$perSequenceValueOutputKindEnum_perSequenceValue =
    const PerSequenceValueOutputKindEnum._('perSequenceValue');

PerSequenceValueOutputKindEnum _$perSequenceValueOutputKindEnumValueOf(
    String name) {
  switch (name) {
    case 'perSequenceValue':
      return _$perSequenceValueOutputKindEnum_perSequenceValue;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PerSequenceValueOutputKindEnum>
    _$perSequenceValueOutputKindEnumValues = BuiltSet<
        PerSequenceValueOutputKindEnum>(const <PerSequenceValueOutputKindEnum>[
  _$perSequenceValueOutputKindEnum_perSequenceValue,
]);

Serializer<PerSequenceValueOutputKindEnum>
    _$perSequenceValueOutputKindEnumSerializer =
    _$PerSequenceValueOutputKindEnumSerializer();

class _$PerSequenceValueOutputKindEnumSerializer
    implements PrimitiveSerializer<PerSequenceValueOutputKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'perSequenceValue': 'per_sequence_value',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'per_sequence_value': 'perSequenceValue',
  };

  @override
  final Iterable<Type> types = const <Type>[PerSequenceValueOutputKindEnum];
  @override
  final String wireName = 'PerSequenceValueOutputKindEnum';

  @override
  Object serialize(
          Serializers serializers, PerSequenceValueOutputKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PerSequenceValueOutputKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PerSequenceValueOutputKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PerSequenceValueOutput extends PerSequenceValueOutput {
  @override
  final PerSequenceValueOutputKindEnum kind;
  @override
  final ModelOutputMetaData output;
  @override
  final num values;

  factory _$PerSequenceValueOutput(
          [void Function(PerSequenceValueOutputBuilder)? updates]) =>
      (PerSequenceValueOutputBuilder()..update(updates))._build();

  _$PerSequenceValueOutput._(
      {required this.kind, required this.output, required this.values})
      : super._();
  @override
  PerSequenceValueOutput rebuild(
          void Function(PerSequenceValueOutputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PerSequenceValueOutputBuilder toBuilder() =>
      PerSequenceValueOutputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PerSequenceValueOutput &&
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
    return (newBuiltValueToStringHelper(r'PerSequenceValueOutput')
          ..add('kind', kind)
          ..add('output', output)
          ..add('values', values))
        .toString();
  }
}

class PerSequenceValueOutputBuilder
    implements Builder<PerSequenceValueOutput, PerSequenceValueOutputBuilder> {
  _$PerSequenceValueOutput? _$v;

  PerSequenceValueOutputKindEnum? _kind;
  PerSequenceValueOutputKindEnum? get kind => _$this._kind;
  set kind(PerSequenceValueOutputKindEnum? kind) => _$this._kind = kind;

  ModelOutputMetaDataBuilder? _output;
  ModelOutputMetaDataBuilder get output =>
      _$this._output ??= ModelOutputMetaDataBuilder();
  set output(ModelOutputMetaDataBuilder? output) => _$this._output = output;

  num? _values;
  num? get values => _$this._values;
  set values(num? values) => _$this._values = values;

  PerSequenceValueOutputBuilder() {
    PerSequenceValueOutput._defaults(this);
  }

  PerSequenceValueOutputBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _output = $v.output.toBuilder();
      _values = $v.values;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PerSequenceValueOutput other) {
    _$v = other as _$PerSequenceValueOutput;
  }

  @override
  void update(void Function(PerSequenceValueOutputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PerSequenceValueOutput build() => _build();

  _$PerSequenceValueOutput _build() {
    _$PerSequenceValueOutput _$result;
    try {
      _$result = _$v ??
          _$PerSequenceValueOutput._(
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'PerSequenceValueOutput', 'kind'),
            output: output.build(),
            values: BuiltValueNullFieldError.checkNotNull(
                values, r'PerSequenceValueOutput', 'values'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'output';
        output.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PerSequenceValueOutput', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
