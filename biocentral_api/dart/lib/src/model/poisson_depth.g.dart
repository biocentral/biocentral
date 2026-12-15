// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'poisson_depth.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PoissonDepthMethodEnum _$poissonDepthMethodEnum_poisson =
    const PoissonDepthMethodEnum._('poisson');

PoissonDepthMethodEnum _$poissonDepthMethodEnumValueOf(String name) {
  switch (name) {
    case 'poisson':
      return _$poissonDepthMethodEnum_poisson;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PoissonDepthMethodEnum> _$poissonDepthMethodEnumValues =
    BuiltSet<PoissonDepthMethodEnum>(const <PoissonDepthMethodEnum>[
  _$poissonDepthMethodEnum_poisson,
]);

Serializer<PoissonDepthMethodEnum> _$poissonDepthMethodEnumSerializer =
    _$PoissonDepthMethodEnumSerializer();

class _$PoissonDepthMethodEnumSerializer
    implements PrimitiveSerializer<PoissonDepthMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'poisson': 'poisson',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'poisson': 'poisson',
  };

  @override
  final Iterable<Type> types = const <Type>[PoissonDepthMethodEnum];
  @override
  final String wireName = 'PoissonDepthMethodEnum';

  @override
  Object serialize(Serializers serializers, PoissonDepthMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PoissonDepthMethodEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PoissonDepthMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PoissonDepth extends PoissonDepth {
  @override
  final PoissonDepthMethodEnum? method;
  @override
  final num mean;
  @override
  final int maxDepth;

  factory _$PoissonDepth([void Function(PoissonDepthBuilder)? updates]) =>
      (PoissonDepthBuilder()..update(updates))._build();

  _$PoissonDepth._({this.method, required this.mean, required this.maxDepth})
      : super._();
  @override
  PoissonDepth rebuild(void Function(PoissonDepthBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PoissonDepthBuilder toBuilder() => PoissonDepthBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PoissonDepth &&
        method == other.method &&
        mean == other.mean &&
        maxDepth == other.maxDepth;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, method.hashCode);
    _$hash = $jc(_$hash, mean.hashCode);
    _$hash = $jc(_$hash, maxDepth.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PoissonDepth')
          ..add('method', method)
          ..add('mean', mean)
          ..add('maxDepth', maxDepth))
        .toString();
  }
}

class PoissonDepthBuilder
    implements Builder<PoissonDepth, PoissonDepthBuilder> {
  _$PoissonDepth? _$v;

  PoissonDepthMethodEnum? _method;
  PoissonDepthMethodEnum? get method => _$this._method;
  set method(PoissonDepthMethodEnum? method) => _$this._method = method;

  num? _mean;
  num? get mean => _$this._mean;
  set mean(num? mean) => _$this._mean = mean;

  int? _maxDepth;
  int? get maxDepth => _$this._maxDepth;
  set maxDepth(int? maxDepth) => _$this._maxDepth = maxDepth;

  PoissonDepthBuilder() {
    PoissonDepth._defaults(this);
  }

  PoissonDepthBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _method = $v.method;
      _mean = $v.mean;
      _maxDepth = $v.maxDepth;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PoissonDepth other) {
    _$v = other as _$PoissonDepth;
  }

  @override
  void update(void Function(PoissonDepthBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PoissonDepth build() => _build();

  _$PoissonDepth _build() {
    final _$result = _$v ??
        _$PoissonDepth._(
          method: method,
          mean: BuiltValueNullFieldError.checkNotNull(
              mean, r'PoissonDepth', 'mean'),
          maxDepth: BuiltValueNullFieldError.checkNotNull(
              maxDepth, r'PoissonDepth', 'maxDepth'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
