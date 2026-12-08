// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_learning_evaluation_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ActiveLearningEvaluationResultTargetEnum
    _$activeLearningEvaluationResultTargetEnum_train =
    const ActiveLearningEvaluationResultTargetEnum._('train');
const ActiveLearningEvaluationResultTargetEnum
    _$activeLearningEvaluationResultTargetEnum_validation =
    const ActiveLearningEvaluationResultTargetEnum._('validation');
const ActiveLearningEvaluationResultTargetEnum
    _$activeLearningEvaluationResultTargetEnum_landscape =
    const ActiveLearningEvaluationResultTargetEnum._('landscape');
const ActiveLearningEvaluationResultTargetEnum
    _$activeLearningEvaluationResultTargetEnum_candidates =
    const ActiveLearningEvaluationResultTargetEnum._('candidates');
const ActiveLearningEvaluationResultTargetEnum
    _$activeLearningEvaluationResultTargetEnum_picked =
    const ActiveLearningEvaluationResultTargetEnum._('picked');

ActiveLearningEvaluationResultTargetEnum
    _$activeLearningEvaluationResultTargetEnumValueOf(String name) {
  switch (name) {
    case 'train':
      return _$activeLearningEvaluationResultTargetEnum_train;
    case 'validation':
      return _$activeLearningEvaluationResultTargetEnum_validation;
    case 'landscape':
      return _$activeLearningEvaluationResultTargetEnum_landscape;
    case 'candidates':
      return _$activeLearningEvaluationResultTargetEnum_candidates;
    case 'picked':
      return _$activeLearningEvaluationResultTargetEnum_picked;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ActiveLearningEvaluationResultTargetEnum>
    _$activeLearningEvaluationResultTargetEnumValues = BuiltSet<
        ActiveLearningEvaluationResultTargetEnum>(const <ActiveLearningEvaluationResultTargetEnum>[
  _$activeLearningEvaluationResultTargetEnum_train,
  _$activeLearningEvaluationResultTargetEnum_validation,
  _$activeLearningEvaluationResultTargetEnum_landscape,
  _$activeLearningEvaluationResultTargetEnum_candidates,
  _$activeLearningEvaluationResultTargetEnum_picked,
]);

Serializer<ActiveLearningEvaluationResultTargetEnum>
    _$activeLearningEvaluationResultTargetEnumSerializer =
    _$ActiveLearningEvaluationResultTargetEnumSerializer();

class _$ActiveLearningEvaluationResultTargetEnumSerializer
    implements PrimitiveSerializer<ActiveLearningEvaluationResultTargetEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'train': 'train',
    'validation': 'validation',
    'landscape': 'landscape',
    'candidates': 'candidates',
    'picked': 'picked',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'train': 'train',
    'validation': 'validation',
    'landscape': 'landscape',
    'candidates': 'candidates',
    'picked': 'picked',
  };

  @override
  final Iterable<Type> types = const <Type>[
    ActiveLearningEvaluationResultTargetEnum
  ];
  @override
  final String wireName = 'ActiveLearningEvaluationResultTargetEnum';

  @override
  Object serialize(Serializers serializers,
          ActiveLearningEvaluationResultTargetEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ActiveLearningEvaluationResultTargetEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ActiveLearningEvaluationResultTargetEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ActiveLearningEvaluationResult extends ActiveLearningEvaluationResult {
  @override
  final ActiveLearningEvaluationResultTargetEnum target;
  @override
  final int iteration;
  @override
  final int nEvaluated;
  @override
  final BuiltList<BootstrappedMetric> metrics;
  @override
  final BuiltList<String>? omitted;

  factory _$ActiveLearningEvaluationResult(
          [void Function(ActiveLearningEvaluationResultBuilder)? updates]) =>
      (ActiveLearningEvaluationResultBuilder()..update(updates))._build();

  _$ActiveLearningEvaluationResult._(
      {required this.target,
      required this.iteration,
      required this.nEvaluated,
      required this.metrics,
      this.omitted})
      : super._();
  @override
  ActiveLearningEvaluationResult rebuild(
          void Function(ActiveLearningEvaluationResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ActiveLearningEvaluationResultBuilder toBuilder() =>
      ActiveLearningEvaluationResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ActiveLearningEvaluationResult &&
        target == other.target &&
        iteration == other.iteration &&
        nEvaluated == other.nEvaluated &&
        metrics == other.metrics &&
        omitted == other.omitted;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, target.hashCode);
    _$hash = $jc(_$hash, iteration.hashCode);
    _$hash = $jc(_$hash, nEvaluated.hashCode);
    _$hash = $jc(_$hash, metrics.hashCode);
    _$hash = $jc(_$hash, omitted.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ActiveLearningEvaluationResult')
          ..add('target', target)
          ..add('iteration', iteration)
          ..add('nEvaluated', nEvaluated)
          ..add('metrics', metrics)
          ..add('omitted', omitted))
        .toString();
  }
}

class ActiveLearningEvaluationResultBuilder
    implements
        Builder<ActiveLearningEvaluationResult,
            ActiveLearningEvaluationResultBuilder> {
  _$ActiveLearningEvaluationResult? _$v;

  ActiveLearningEvaluationResultTargetEnum? _target;
  ActiveLearningEvaluationResultTargetEnum? get target => _$this._target;
  set target(ActiveLearningEvaluationResultTargetEnum? target) =>
      _$this._target = target;

  int? _iteration;
  int? get iteration => _$this._iteration;
  set iteration(int? iteration) => _$this._iteration = iteration;

  int? _nEvaluated;
  int? get nEvaluated => _$this._nEvaluated;
  set nEvaluated(int? nEvaluated) => _$this._nEvaluated = nEvaluated;

  ListBuilder<BootstrappedMetric>? _metrics;
  ListBuilder<BootstrappedMetric> get metrics =>
      _$this._metrics ??= ListBuilder<BootstrappedMetric>();
  set metrics(ListBuilder<BootstrappedMetric>? metrics) =>
      _$this._metrics = metrics;

  ListBuilder<String>? _omitted;
  ListBuilder<String> get omitted => _$this._omitted ??= ListBuilder<String>();
  set omitted(ListBuilder<String>? omitted) => _$this._omitted = omitted;

  ActiveLearningEvaluationResultBuilder() {
    ActiveLearningEvaluationResult._defaults(this);
  }

  ActiveLearningEvaluationResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _target = $v.target;
      _iteration = $v.iteration;
      _nEvaluated = $v.nEvaluated;
      _metrics = $v.metrics.toBuilder();
      _omitted = $v.omitted?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ActiveLearningEvaluationResult other) {
    _$v = other as _$ActiveLearningEvaluationResult;
  }

  @override
  void update(void Function(ActiveLearningEvaluationResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ActiveLearningEvaluationResult build() => _build();

  _$ActiveLearningEvaluationResult _build() {
    _$ActiveLearningEvaluationResult _$result;
    try {
      _$result = _$v ??
          _$ActiveLearningEvaluationResult._(
            target: BuiltValueNullFieldError.checkNotNull(
                target, r'ActiveLearningEvaluationResult', 'target'),
            iteration: BuiltValueNullFieldError.checkNotNull(
                iteration, r'ActiveLearningEvaluationResult', 'iteration'),
            nEvaluated: BuiltValueNullFieldError.checkNotNull(
                nEvaluated, r'ActiveLearningEvaluationResult', 'nEvaluated'),
            metrics: metrics.build(),
            omitted: _omitted?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'metrics';
        metrics.build();
        _$failedField = 'omitted';
        _omitted?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ActiveLearningEvaluationResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
