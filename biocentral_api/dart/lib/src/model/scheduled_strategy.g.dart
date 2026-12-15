// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scheduled_strategy.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ScheduledStrategy extends ScheduledStrategy {
  @override
  final int fromRound;
  @override
  final Strategy strategy;

  factory _$ScheduledStrategy(
          [void Function(ScheduledStrategyBuilder)? updates]) =>
      (ScheduledStrategyBuilder()..update(updates))._build();

  _$ScheduledStrategy._({required this.fromRound, required this.strategy})
      : super._();
  @override
  ScheduledStrategy rebuild(void Function(ScheduledStrategyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ScheduledStrategyBuilder toBuilder() =>
      ScheduledStrategyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ScheduledStrategy &&
        fromRound == other.fromRound &&
        strategy == other.strategy;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fromRound.hashCode);
    _$hash = $jc(_$hash, strategy.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ScheduledStrategy')
          ..add('fromRound', fromRound)
          ..add('strategy', strategy))
        .toString();
  }
}

class ScheduledStrategyBuilder
    implements Builder<ScheduledStrategy, ScheduledStrategyBuilder> {
  _$ScheduledStrategy? _$v;

  int? _fromRound;
  int? get fromRound => _$this._fromRound;
  set fromRound(int? fromRound) => _$this._fromRound = fromRound;

  StrategyBuilder? _strategy;
  StrategyBuilder get strategy => _$this._strategy ??= StrategyBuilder();
  set strategy(StrategyBuilder? strategy) => _$this._strategy = strategy;

  ScheduledStrategyBuilder() {
    ScheduledStrategy._defaults(this);
  }

  ScheduledStrategyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fromRound = $v.fromRound;
      _strategy = $v.strategy.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ScheduledStrategy other) {
    _$v = other as _$ScheduledStrategy;
  }

  @override
  void update(void Function(ScheduledStrategyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ScheduledStrategy build() => _build();

  _$ScheduledStrategy _build() {
    _$ScheduledStrategy _$result;
    try {
      _$result = _$v ??
          _$ScheduledStrategy._(
            fromRound: BuiltValueNullFieldError.checkNotNull(
                fromRound, r'ScheduledStrategy', 'fromRound'),
            strategy: strategy.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'strategy';
        strategy.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ScheduledStrategy', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
