// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mutation_generation_strategy.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MutationGenerationStrategyMethodEnum
    _$mutationGenerationStrategyMethodEnum_mutateBestMeasured =
    const MutationGenerationStrategyMethodEnum._('mutateBestMeasured');

MutationGenerationStrategyMethodEnum
    _$mutationGenerationStrategyMethodEnumValueOf(String name) {
  switch (name) {
    case 'mutateBestMeasured':
      return _$mutationGenerationStrategyMethodEnum_mutateBestMeasured;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MutationGenerationStrategyMethodEnum>
    _$mutationGenerationStrategyMethodEnumValues = BuiltSet<
        MutationGenerationStrategyMethodEnum>(const <MutationGenerationStrategyMethodEnum>[
  _$mutationGenerationStrategyMethodEnum_mutateBestMeasured,
]);

Serializer<MutationGenerationStrategyMethodEnum>
    _$mutationGenerationStrategyMethodEnumSerializer =
    _$MutationGenerationStrategyMethodEnumSerializer();

class _$MutationGenerationStrategyMethodEnumSerializer
    implements PrimitiveSerializer<MutationGenerationStrategyMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'mutateBestMeasured': 'mutate_best_measured',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'mutate_best_measured': 'mutateBestMeasured',
  };

  @override
  final Iterable<Type> types = const <Type>[
    MutationGenerationStrategyMethodEnum
  ];
  @override
  final String wireName = 'MutationGenerationStrategyMethodEnum';

  @override
  Object serialize(
          Serializers serializers, MutationGenerationStrategyMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MutationGenerationStrategyMethodEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MutationGenerationStrategyMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MutationGenerationStrategy extends MutationGenerationStrategy {
  @override
  final OneOf oneOf;

  factory _$MutationGenerationStrategy(
          [void Function(MutationGenerationStrategyBuilder)? updates]) =>
      (MutationGenerationStrategyBuilder()..update(updates))._build();

  _$MutationGenerationStrategy._({required this.oneOf}) : super._();
  @override
  MutationGenerationStrategy rebuild(
          void Function(MutationGenerationStrategyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MutationGenerationStrategyBuilder toBuilder() =>
      MutationGenerationStrategyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MutationGenerationStrategy && oneOf == other.oneOf;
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
    return (newBuiltValueToStringHelper(r'MutationGenerationStrategy')
          ..add('oneOf', oneOf))
        .toString();
  }
}

class MutationGenerationStrategyBuilder
    implements
        Builder<MutationGenerationStrategy, MutationGenerationStrategyBuilder> {
  _$MutationGenerationStrategy? _$v;

  OneOf? _oneOf;
  OneOf? get oneOf => _$this._oneOf;
  set oneOf(OneOf? oneOf) => _$this._oneOf = oneOf;

  MutationGenerationStrategyBuilder() {
    MutationGenerationStrategy._defaults(this);
  }

  MutationGenerationStrategyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _oneOf = $v.oneOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MutationGenerationStrategy other) {
    _$v = other as _$MutationGenerationStrategy;
  }

  @override
  void update(void Function(MutationGenerationStrategyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MutationGenerationStrategy build() => _build();

  _$MutationGenerationStrategy _build() {
    final _$result = _$v ??
        _$MutationGenerationStrategy._(
          oneOf: BuiltValueNullFieldError.checkNotNull(
              oneOf, r'MutationGenerationStrategy', 'oneOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
