// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uniform_depth.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UniformDepthMethodEnum _$uniformDepthMethodEnum_uniform =
    const UniformDepthMethodEnum._('uniform');

UniformDepthMethodEnum _$uniformDepthMethodEnumValueOf(String name) {
  switch (name) {
    case 'uniform':
      return _$uniformDepthMethodEnum_uniform;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UniformDepthMethodEnum> _$uniformDepthMethodEnumValues =
    BuiltSet<UniformDepthMethodEnum>(const <UniformDepthMethodEnum>[
  _$uniformDepthMethodEnum_uniform,
]);

Serializer<UniformDepthMethodEnum> _$uniformDepthMethodEnumSerializer =
    _$UniformDepthMethodEnumSerializer();

class _$UniformDepthMethodEnumSerializer
    implements PrimitiveSerializer<UniformDepthMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'uniform': 'uniform',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'uniform': 'uniform',
  };

  @override
  final Iterable<Type> types = const <Type>[UniformDepthMethodEnum];
  @override
  final String wireName = 'UniformDepthMethodEnum';

  @override
  Object serialize(Serializers serializers, UniformDepthMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UniformDepthMethodEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UniformDepthMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$UniformDepth extends UniformDepth {
  @override
  final UniformDepthMethodEnum? method;
  @override
  final int? minDepth;
  @override
  final int maxDepth;

  factory _$UniformDepth([void Function(UniformDepthBuilder)? updates]) =>
      (UniformDepthBuilder()..update(updates))._build();

  _$UniformDepth._({this.method, this.minDepth, required this.maxDepth})
      : super._();
  @override
  UniformDepth rebuild(void Function(UniformDepthBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UniformDepthBuilder toBuilder() => UniformDepthBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UniformDepth &&
        method == other.method &&
        minDepth == other.minDepth &&
        maxDepth == other.maxDepth;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, method.hashCode);
    _$hash = $jc(_$hash, minDepth.hashCode);
    _$hash = $jc(_$hash, maxDepth.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UniformDepth')
          ..add('method', method)
          ..add('minDepth', minDepth)
          ..add('maxDepth', maxDepth))
        .toString();
  }
}

class UniformDepthBuilder
    implements Builder<UniformDepth, UniformDepthBuilder> {
  _$UniformDepth? _$v;

  UniformDepthMethodEnum? _method;
  UniformDepthMethodEnum? get method => _$this._method;
  set method(UniformDepthMethodEnum? method) => _$this._method = method;

  int? _minDepth;
  int? get minDepth => _$this._minDepth;
  set minDepth(int? minDepth) => _$this._minDepth = minDepth;

  int? _maxDepth;
  int? get maxDepth => _$this._maxDepth;
  set maxDepth(int? maxDepth) => _$this._maxDepth = maxDepth;

  UniformDepthBuilder() {
    UniformDepth._defaults(this);
  }

  UniformDepthBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _method = $v.method;
      _minDepth = $v.minDepth;
      _maxDepth = $v.maxDepth;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UniformDepth other) {
    _$v = other as _$UniformDepth;
  }

  @override
  void update(void Function(UniformDepthBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UniformDepth build() => _build();

  _$UniformDepth _build() {
    final _$result = _$v ??
        _$UniformDepth._(
          method: method,
          minDepth: minDepth,
          maxDepth: BuiltValueNullFieldError.checkNotNull(
              maxDepth, r'UniformDepth', 'maxDepth'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
