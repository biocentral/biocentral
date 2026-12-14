// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mutate_best_measured.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MutateBestMeasuredMethodEnum
    _$mutateBestMeasuredMethodEnum_mutateBestMeasured =
    const MutateBestMeasuredMethodEnum._('mutateBestMeasured');

MutateBestMeasuredMethodEnum _$mutateBestMeasuredMethodEnumValueOf(
    String name) {
  switch (name) {
    case 'mutateBestMeasured':
      return _$mutateBestMeasuredMethodEnum_mutateBestMeasured;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MutateBestMeasuredMethodEnum>
    _$mutateBestMeasuredMethodEnumValues =
    BuiltSet<MutateBestMeasuredMethodEnum>(const <MutateBestMeasuredMethodEnum>[
  _$mutateBestMeasuredMethodEnum_mutateBestMeasured,
]);

Serializer<MutateBestMeasuredMethodEnum>
    _$mutateBestMeasuredMethodEnumSerializer =
    _$MutateBestMeasuredMethodEnumSerializer();

class _$MutateBestMeasuredMethodEnumSerializer
    implements PrimitiveSerializer<MutateBestMeasuredMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'mutateBestMeasured': 'mutate_best_measured',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'mutate_best_measured': 'mutateBestMeasured',
  };

  @override
  final Iterable<Type> types = const <Type>[MutateBestMeasuredMethodEnum];
  @override
  final String wireName = 'MutateBestMeasuredMethodEnum';

  @override
  Object serialize(Serializers serializers, MutateBestMeasuredMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MutateBestMeasuredMethodEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MutateBestMeasuredMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MutateBestMeasured extends MutateBestMeasured {
  @override
  final SubstitutionDepth? substitutionDepth;
  @override
  final MutateBestMeasuredMethodEnum? method;
  @override
  final int? topK;

  factory _$MutateBestMeasured(
          [void Function(MutateBestMeasuredBuilder)? updates]) =>
      (MutateBestMeasuredBuilder()..update(updates))._build();

  _$MutateBestMeasured._({this.substitutionDepth, this.method, this.topK})
      : super._();
  @override
  MutateBestMeasured rebuild(
          void Function(MutateBestMeasuredBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MutateBestMeasuredBuilder toBuilder() =>
      MutateBestMeasuredBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MutateBestMeasured &&
        substitutionDepth == other.substitutionDepth &&
        method == other.method &&
        topK == other.topK;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, substitutionDepth.hashCode);
    _$hash = $jc(_$hash, method.hashCode);
    _$hash = $jc(_$hash, topK.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MutateBestMeasured')
          ..add('substitutionDepth', substitutionDepth)
          ..add('method', method)
          ..add('topK', topK))
        .toString();
  }
}

class MutateBestMeasuredBuilder
    implements Builder<MutateBestMeasured, MutateBestMeasuredBuilder> {
  _$MutateBestMeasured? _$v;

  SubstitutionDepthBuilder? _substitutionDepth;
  SubstitutionDepthBuilder get substitutionDepth =>
      _$this._substitutionDepth ??= SubstitutionDepthBuilder();
  set substitutionDepth(SubstitutionDepthBuilder? substitutionDepth) =>
      _$this._substitutionDepth = substitutionDepth;

  MutateBestMeasuredMethodEnum? _method;
  MutateBestMeasuredMethodEnum? get method => _$this._method;
  set method(MutateBestMeasuredMethodEnum? method) => _$this._method = method;

  int? _topK;
  int? get topK => _$this._topK;
  set topK(int? topK) => _$this._topK = topK;

  MutateBestMeasuredBuilder() {
    MutateBestMeasured._defaults(this);
  }

  MutateBestMeasuredBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _substitutionDepth = $v.substitutionDepth?.toBuilder();
      _method = $v.method;
      _topK = $v.topK;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MutateBestMeasured other) {
    _$v = other as _$MutateBestMeasured;
  }

  @override
  void update(void Function(MutateBestMeasuredBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MutateBestMeasured build() => _build();

  _$MutateBestMeasured _build() {
    _$MutateBestMeasured _$result;
    try {
      _$result = _$v ??
          _$MutateBestMeasured._(
            substitutionDepth: _substitutionDepth?.build(),
            method: method,
            topK: topK,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'substitutionDepth';
        _substitutionDepth?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MutateBestMeasured', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
