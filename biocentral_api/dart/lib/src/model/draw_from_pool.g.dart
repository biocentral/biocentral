// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'draw_from_pool.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DrawFromPoolMethodEnum _$drawFromPoolMethodEnum_drawFromPool =
    const DrawFromPoolMethodEnum._('drawFromPool');

DrawFromPoolMethodEnum _$drawFromPoolMethodEnumValueOf(String name) {
  switch (name) {
    case 'drawFromPool':
      return _$drawFromPoolMethodEnum_drawFromPool;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DrawFromPoolMethodEnum> _$drawFromPoolMethodEnumValues =
    BuiltSet<DrawFromPoolMethodEnum>(const <DrawFromPoolMethodEnum>[
  _$drawFromPoolMethodEnum_drawFromPool,
]);

Serializer<DrawFromPoolMethodEnum> _$drawFromPoolMethodEnumSerializer =
    _$DrawFromPoolMethodEnumSerializer();

class _$DrawFromPoolMethodEnumSerializer
    implements PrimitiveSerializer<DrawFromPoolMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'drawFromPool': 'draw_from_pool',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'draw_from_pool': 'drawFromPool',
  };

  @override
  final Iterable<Type> types = const <Type>[DrawFromPoolMethodEnum];
  @override
  final String wireName = 'DrawFromPoolMethodEnum';

  @override
  Object serialize(Serializers serializers, DrawFromPoolMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DrawFromPoolMethodEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DrawFromPoolMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$DrawFromPool extends DrawFromPool {
  @override
  final DrawFromPoolMethodEnum? method;

  factory _$DrawFromPool([void Function(DrawFromPoolBuilder)? updates]) =>
      (DrawFromPoolBuilder()..update(updates))._build();

  _$DrawFromPool._({this.method}) : super._();
  @override
  DrawFromPool rebuild(void Function(DrawFromPoolBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DrawFromPoolBuilder toBuilder() => DrawFromPoolBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DrawFromPool && method == other.method;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, method.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DrawFromPool')..add('method', method))
        .toString();
  }
}

class DrawFromPoolBuilder
    implements Builder<DrawFromPool, DrawFromPoolBuilder> {
  _$DrawFromPool? _$v;

  DrawFromPoolMethodEnum? _method;
  DrawFromPoolMethodEnum? get method => _$this._method;
  set method(DrawFromPoolMethodEnum? method) => _$this._method = method;

  DrawFromPoolBuilder() {
    DrawFromPool._defaults(this);
  }

  DrawFromPoolBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _method = $v.method;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DrawFromPool other) {
    _$v = other as _$DrawFromPool;
  }

  @override
  void update(void Function(DrawFromPoolBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DrawFromPool build() => _build();

  _$DrawFromPool _build() {
    final _$result = _$v ??
        _$DrawFromPool._(
          method: method,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
