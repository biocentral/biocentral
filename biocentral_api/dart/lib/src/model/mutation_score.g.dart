// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mutation_score.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MutationScore extends MutationScore {
  @override
  final Mutation mutation;
  @override
  final num value;

  factory _$MutationScore([void Function(MutationScoreBuilder)? updates]) =>
      (MutationScoreBuilder()..update(updates))._build();

  _$MutationScore._({required this.mutation, required this.value}) : super._();
  @override
  MutationScore rebuild(void Function(MutationScoreBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MutationScoreBuilder toBuilder() => MutationScoreBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MutationScore &&
        mutation == other.mutation &&
        value == other.value;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, mutation.hashCode);
    _$hash = $jc(_$hash, value.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MutationScore')
          ..add('mutation', mutation)
          ..add('value', value))
        .toString();
  }
}

class MutationScoreBuilder
    implements Builder<MutationScore, MutationScoreBuilder> {
  _$MutationScore? _$v;

  MutationBuilder? _mutation;
  MutationBuilder get mutation => _$this._mutation ??= MutationBuilder();
  set mutation(MutationBuilder? mutation) => _$this._mutation = mutation;

  num? _value;
  num? get value => _$this._value;
  set value(num? value) => _$this._value = value;

  MutationScoreBuilder() {
    MutationScore._defaults(this);
  }

  MutationScoreBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _mutation = $v.mutation.toBuilder();
      _value = $v.value;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MutationScore other) {
    _$v = other as _$MutationScore;
  }

  @override
  void update(void Function(MutationScoreBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MutationScore build() => _build();

  _$MutationScore _build() {
    _$MutationScore _$result;
    try {
      _$result = _$v ??
          _$MutationScore._(
            mutation: mutation.build(),
            value: BuiltValueNullFieldError.checkNotNull(
                value, r'MutationScore', 'value'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'mutation';
        mutation.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MutationScore', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
