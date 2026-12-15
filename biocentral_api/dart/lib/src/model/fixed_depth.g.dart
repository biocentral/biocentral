// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fixed_depth.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const FixedDepthMethodEnum _$fixedDepthMethodEnum_fixed =
    const FixedDepthMethodEnum._('fixed');

FixedDepthMethodEnum _$fixedDepthMethodEnumValueOf(String name) {
  switch (name) {
    case 'fixed':
      return _$fixedDepthMethodEnum_fixed;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FixedDepthMethodEnum> _$fixedDepthMethodEnumValues =
    BuiltSet<FixedDepthMethodEnum>(const <FixedDepthMethodEnum>[
  _$fixedDepthMethodEnum_fixed,
]);

Serializer<FixedDepthMethodEnum> _$fixedDepthMethodEnumSerializer =
    _$FixedDepthMethodEnumSerializer();

class _$FixedDepthMethodEnumSerializer
    implements PrimitiveSerializer<FixedDepthMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'fixed': 'fixed',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'fixed': 'fixed',
  };

  @override
  final Iterable<Type> types = const <Type>[FixedDepthMethodEnum];
  @override
  final String wireName = 'FixedDepthMethodEnum';

  @override
  Object serialize(Serializers serializers, FixedDepthMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FixedDepthMethodEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FixedDepthMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FixedDepth extends FixedDepth {
  @override
  final FixedDepthMethodEnum? method;
  @override
  final int? depth;

  factory _$FixedDepth([void Function(FixedDepthBuilder)? updates]) =>
      (FixedDepthBuilder()..update(updates))._build();

  _$FixedDepth._({this.method, this.depth}) : super._();
  @override
  FixedDepth rebuild(void Function(FixedDepthBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FixedDepthBuilder toBuilder() => FixedDepthBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FixedDepth &&
        method == other.method &&
        depth == other.depth;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, method.hashCode);
    _$hash = $jc(_$hash, depth.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FixedDepth')
          ..add('method', method)
          ..add('depth', depth))
        .toString();
  }
}

class FixedDepthBuilder implements Builder<FixedDepth, FixedDepthBuilder> {
  _$FixedDepth? _$v;

  FixedDepthMethodEnum? _method;
  FixedDepthMethodEnum? get method => _$this._method;
  set method(FixedDepthMethodEnum? method) => _$this._method = method;

  int? _depth;
  int? get depth => _$this._depth;
  set depth(int? depth) => _$this._depth = depth;

  FixedDepthBuilder() {
    FixedDepth._defaults(this);
  }

  FixedDepthBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _method = $v.method;
      _depth = $v.depth;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FixedDepth other) {
    _$v = other as _$FixedDepth;
  }

  @override
  void update(void Function(FixedDepthBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FixedDepth build() => _build();

  _$FixedDepth _build() {
    final _$result = _$v ??
        _$FixedDepth._(
          method: method,
          depth: depth,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
