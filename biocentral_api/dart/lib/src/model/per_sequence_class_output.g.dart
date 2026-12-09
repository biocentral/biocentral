// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'per_sequence_class_output.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PerSequenceClassOutputKindEnum
    _$perSequenceClassOutputKindEnum_perSequenceClass =
    const PerSequenceClassOutputKindEnum._('perSequenceClass');

PerSequenceClassOutputKindEnum _$perSequenceClassOutputKindEnumValueOf(
    String name) {
  switch (name) {
    case 'perSequenceClass':
      return _$perSequenceClassOutputKindEnum_perSequenceClass;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PerSequenceClassOutputKindEnum>
    _$perSequenceClassOutputKindEnumValues = BuiltSet<
        PerSequenceClassOutputKindEnum>(const <PerSequenceClassOutputKindEnum>[
  _$perSequenceClassOutputKindEnum_perSequenceClass,
]);

Serializer<PerSequenceClassOutputKindEnum>
    _$perSequenceClassOutputKindEnumSerializer =
    _$PerSequenceClassOutputKindEnumSerializer();

class _$PerSequenceClassOutputKindEnumSerializer
    implements PrimitiveSerializer<PerSequenceClassOutputKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'perSequenceClass': 'per_sequence_class',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'per_sequence_class': 'perSequenceClass',
  };

  @override
  final Iterable<Type> types = const <Type>[PerSequenceClassOutputKindEnum];
  @override
  final String wireName = 'PerSequenceClassOutputKindEnum';

  @override
  Object serialize(
          Serializers serializers, PerSequenceClassOutputKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PerSequenceClassOutputKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PerSequenceClassOutputKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PerSequenceClassOutput extends PerSequenceClassOutput {
  @override
  final PerSequenceClassOutputKindEnum kind;
  @override
  final ModelOutputMetaData output;
  @override
  final String values;

  factory _$PerSequenceClassOutput(
          [void Function(PerSequenceClassOutputBuilder)? updates]) =>
      (PerSequenceClassOutputBuilder()..update(updates))._build();

  _$PerSequenceClassOutput._(
      {required this.kind, required this.output, required this.values})
      : super._();
  @override
  PerSequenceClassOutput rebuild(
          void Function(PerSequenceClassOutputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PerSequenceClassOutputBuilder toBuilder() =>
      PerSequenceClassOutputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PerSequenceClassOutput &&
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
    return (newBuiltValueToStringHelper(r'PerSequenceClassOutput')
          ..add('kind', kind)
          ..add('output', output)
          ..add('values', values))
        .toString();
  }
}

class PerSequenceClassOutputBuilder
    implements Builder<PerSequenceClassOutput, PerSequenceClassOutputBuilder> {
  _$PerSequenceClassOutput? _$v;

  PerSequenceClassOutputKindEnum? _kind;
  PerSequenceClassOutputKindEnum? get kind => _$this._kind;
  set kind(PerSequenceClassOutputKindEnum? kind) => _$this._kind = kind;

  ModelOutputMetaDataBuilder? _output;
  ModelOutputMetaDataBuilder get output =>
      _$this._output ??= ModelOutputMetaDataBuilder();
  set output(ModelOutputMetaDataBuilder? output) => _$this._output = output;

  String? _values;
  String? get values => _$this._values;
  set values(String? values) => _$this._values = values;

  PerSequenceClassOutputBuilder() {
    PerSequenceClassOutput._defaults(this);
  }

  PerSequenceClassOutputBuilder get _$this {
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
  void replace(PerSequenceClassOutput other) {
    _$v = other as _$PerSequenceClassOutput;
  }

  @override
  void update(void Function(PerSequenceClassOutputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PerSequenceClassOutput build() => _build();

  _$PerSequenceClassOutput _build() {
    _$PerSequenceClassOutput _$result;
    try {
      _$result = _$v ??
          _$PerSequenceClassOutput._(
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'PerSequenceClassOutput', 'kind'),
            output: output.build(),
            values: BuiltValueNullFieldError.checkNotNull(
                values, r'PerSequenceClassOutput', 'values'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'output';
        output.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PerSequenceClassOutput', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
