// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uni_prot_feature.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UniProtFeature extends UniProtFeature {
  @override
  final String type;
  @override
  final int start;
  @override
  final int end;
  @override
  final String? description;
  @override
  final String? featureId;
  @override
  final String? evidence;
  @override
  final String? original;
  @override
  final String? variation;

  factory _$UniProtFeature([void Function(UniProtFeatureBuilder)? updates]) =>
      (UniProtFeatureBuilder()..update(updates))._build();

  _$UniProtFeature._(
      {required this.type,
      required this.start,
      required this.end,
      this.description,
      this.featureId,
      this.evidence,
      this.original,
      this.variation})
      : super._();
  @override
  UniProtFeature rebuild(void Function(UniProtFeatureBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UniProtFeatureBuilder toBuilder() => UniProtFeatureBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UniProtFeature &&
        type == other.type &&
        start == other.start &&
        end == other.end &&
        description == other.description &&
        featureId == other.featureId &&
        evidence == other.evidence &&
        original == other.original &&
        variation == other.variation;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, featureId.hashCode);
    _$hash = $jc(_$hash, evidence.hashCode);
    _$hash = $jc(_$hash, original.hashCode);
    _$hash = $jc(_$hash, variation.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UniProtFeature')
          ..add('type', type)
          ..add('start', start)
          ..add('end', end)
          ..add('description', description)
          ..add('featureId', featureId)
          ..add('evidence', evidence)
          ..add('original', original)
          ..add('variation', variation))
        .toString();
  }
}

class UniProtFeatureBuilder
    implements Builder<UniProtFeature, UniProtFeatureBuilder> {
  _$UniProtFeature? _$v;

  String? _type;
  String? get type => _$this._type;
  set type(String? type) => _$this._type = type;

  int? _start;
  int? get start => _$this._start;
  set start(int? start) => _$this._start = start;

  int? _end;
  int? get end => _$this._end;
  set end(int? end) => _$this._end = end;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _featureId;
  String? get featureId => _$this._featureId;
  set featureId(String? featureId) => _$this._featureId = featureId;

  String? _evidence;
  String? get evidence => _$this._evidence;
  set evidence(String? evidence) => _$this._evidence = evidence;

  String? _original;
  String? get original => _$this._original;
  set original(String? original) => _$this._original = original;

  String? _variation;
  String? get variation => _$this._variation;
  set variation(String? variation) => _$this._variation = variation;

  UniProtFeatureBuilder() {
    UniProtFeature._defaults(this);
  }

  UniProtFeatureBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _type = $v.type;
      _start = $v.start;
      _end = $v.end;
      _description = $v.description;
      _featureId = $v.featureId;
      _evidence = $v.evidence;
      _original = $v.original;
      _variation = $v.variation;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UniProtFeature other) {
    _$v = other as _$UniProtFeature;
  }

  @override
  void update(void Function(UniProtFeatureBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UniProtFeature build() => _build();

  _$UniProtFeature _build() {
    final _$result = _$v ??
        _$UniProtFeature._(
          type: BuiltValueNullFieldError.checkNotNull(
              type, r'UniProtFeature', 'type'),
          start: BuiltValueNullFieldError.checkNotNull(
              start, r'UniProtFeature', 'start'),
          end: BuiltValueNullFieldError.checkNotNull(
              end, r'UniProtFeature', 'end'),
          description: description,
          featureId: featureId,
          evidence: evidence,
          original: original,
          variation: variation,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
