// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'strategy.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StrategyMethodEnum _$strategyMethodEnum_mutateBestMeasured =
    const StrategyMethodEnum._('mutateBestMeasured');

StrategyMethodEnum _$strategyMethodEnumValueOf(String name) {
  switch (name) {
    case 'mutateBestMeasured':
      return _$strategyMethodEnum_mutateBestMeasured;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StrategyMethodEnum> _$strategyMethodEnumValues =
    BuiltSet<StrategyMethodEnum>(const <StrategyMethodEnum>[
  _$strategyMethodEnum_mutateBestMeasured,
]);

Serializer<StrategyMethodEnum> _$strategyMethodEnumSerializer =
    _$StrategyMethodEnumSerializer();

class _$StrategyMethodEnumSerializer
    implements PrimitiveSerializer<StrategyMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'mutateBestMeasured': 'mutate_best_measured',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'mutate_best_measured': 'mutateBestMeasured',
  };

  @override
  final Iterable<Type> types = const <Type>[StrategyMethodEnum];
  @override
  final String wireName = 'StrategyMethodEnum';

  @override
  Object serialize(Serializers serializers, StrategyMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StrategyMethodEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StrategyMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Strategy extends Strategy {
  @override
  final OneOf oneOf;

  factory _$Strategy([void Function(StrategyBuilder)? updates]) =>
      (StrategyBuilder()..update(updates))._build();

  _$Strategy._({required this.oneOf}) : super._();
  @override
  Strategy rebuild(void Function(StrategyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StrategyBuilder toBuilder() => StrategyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Strategy && oneOf == other.oneOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, oneOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Strategy')..add('oneOf', oneOf))
        .toString();
  }
}

class StrategyBuilder implements Builder<Strategy, StrategyBuilder> {
  _$Strategy? _$v;

  OneOf? _oneOf;
  OneOf? get oneOf => _$this._oneOf;
  set oneOf(OneOf? oneOf) => _$this._oneOf = oneOf;

  StrategyBuilder() {
    Strategy._defaults(this);
  }

  StrategyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _oneOf = $v.oneOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Strategy other) {
    _$v = other as _$Strategy;
  }

  @override
  void update(void Function(StrategyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Strategy build() => _build();

  _$Strategy _build() {
    final _$result = _$v ??
        _$Strategy._(
          oneOf: BuiltValueNullFieldError.checkNotNull(
              oneOf, r'Strategy', 'oneOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
