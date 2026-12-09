// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'per_residue_class_output.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PerResidueClassOutputKindEnum
    _$perResidueClassOutputKindEnum_perResidueClass =
    const PerResidueClassOutputKindEnum._('perResidueClass');

PerResidueClassOutputKindEnum _$perResidueClassOutputKindEnumValueOf(
    String name) {
  switch (name) {
    case 'perResidueClass':
      return _$perResidueClassOutputKindEnum_perResidueClass;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PerResidueClassOutputKindEnum>
    _$perResidueClassOutputKindEnumValues = BuiltSet<
        PerResidueClassOutputKindEnum>(const <PerResidueClassOutputKindEnum>[
  _$perResidueClassOutputKindEnum_perResidueClass,
]);

Serializer<PerResidueClassOutputKindEnum>
    _$perResidueClassOutputKindEnumSerializer =
    _$PerResidueClassOutputKindEnumSerializer();

class _$PerResidueClassOutputKindEnumSerializer
    implements PrimitiveSerializer<PerResidueClassOutputKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'perResidueClass': 'per_residue_class',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'per_residue_class': 'perResidueClass',
  };

  @override
  final Iterable<Type> types = const <Type>[PerResidueClassOutputKindEnum];
  @override
  final String wireName = 'PerResidueClassOutputKindEnum';

  @override
  Object serialize(
          Serializers serializers, PerResidueClassOutputKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PerResidueClassOutputKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PerResidueClassOutputKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PerResidueClassOutput extends PerResidueClassOutput {
  @override
  final PerResidueClassOutputKindEnum kind;
  @override
  final ModelOutputMetaData output;
  @override
  final String values;

  factory _$PerResidueClassOutput(
          [void Function(PerResidueClassOutputBuilder)? updates]) =>
      (PerResidueClassOutputBuilder()..update(updates))._build();

  _$PerResidueClassOutput._(
      {required this.kind, required this.output, required this.values})
      : super._();
  @override
  PerResidueClassOutput rebuild(
          void Function(PerResidueClassOutputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PerResidueClassOutputBuilder toBuilder() =>
      PerResidueClassOutputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PerResidueClassOutput &&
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
    return (newBuiltValueToStringHelper(r'PerResidueClassOutput')
          ..add('kind', kind)
          ..add('output', output)
          ..add('values', values))
        .toString();
  }
}

class PerResidueClassOutputBuilder
    implements Builder<PerResidueClassOutput, PerResidueClassOutputBuilder> {
  _$PerResidueClassOutput? _$v;

  PerResidueClassOutputKindEnum? _kind;
  PerResidueClassOutputKindEnum? get kind => _$this._kind;
  set kind(PerResidueClassOutputKindEnum? kind) => _$this._kind = kind;

  ModelOutputMetaDataBuilder? _output;
  ModelOutputMetaDataBuilder get output =>
      _$this._output ??= ModelOutputMetaDataBuilder();
  set output(ModelOutputMetaDataBuilder? output) => _$this._output = output;

  String? _values;
  String? get values => _$this._values;
  set values(String? values) => _$this._values = values;

  PerResidueClassOutputBuilder() {
    PerResidueClassOutput._defaults(this);
  }

  PerResidueClassOutputBuilder get _$this {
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
  void replace(PerResidueClassOutput other) {
    _$v = other as _$PerResidueClassOutput;
  }

  @override
  void update(void Function(PerResidueClassOutputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PerResidueClassOutput build() => _build();

  _$PerResidueClassOutput _build() {
    _$PerResidueClassOutput _$result;
    try {
      _$result = _$v ??
          _$PerResidueClassOutput._(
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'PerResidueClassOutput', 'kind'),
            output: output.build(),
            values: BuiltValueNullFieldError.checkNotNull(
                values, r'PerResidueClassOutput', 'values'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'output';
        output.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PerResidueClassOutput', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
