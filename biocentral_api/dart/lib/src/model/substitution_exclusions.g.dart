// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'substitution_exclusions.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SubstitutionExclusions extends SubstitutionExclusions {
  @override
  final String? everywhere;
  @override
  final BuiltMap<String, String>? atPositions;

  factory _$SubstitutionExclusions(
          [void Function(SubstitutionExclusionsBuilder)? updates]) =>
      (SubstitutionExclusionsBuilder()..update(updates))._build();

  _$SubstitutionExclusions._({this.everywhere, this.atPositions}) : super._();
  @override
  SubstitutionExclusions rebuild(
          void Function(SubstitutionExclusionsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SubstitutionExclusionsBuilder toBuilder() =>
      SubstitutionExclusionsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SubstitutionExclusions &&
        everywhere == other.everywhere &&
        atPositions == other.atPositions;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, everywhere.hashCode);
    _$hash = $jc(_$hash, atPositions.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SubstitutionExclusions')
          ..add('everywhere', everywhere)
          ..add('atPositions', atPositions))
        .toString();
  }
}

class SubstitutionExclusionsBuilder
    implements Builder<SubstitutionExclusions, SubstitutionExclusionsBuilder> {
  _$SubstitutionExclusions? _$v;

  String? _everywhere;
  String? get everywhere => _$this._everywhere;
  set everywhere(String? everywhere) => _$this._everywhere = everywhere;

  MapBuilder<String, String>? _atPositions;
  MapBuilder<String, String> get atPositions =>
      _$this._atPositions ??= MapBuilder<String, String>();
  set atPositions(MapBuilder<String, String>? atPositions) =>
      _$this._atPositions = atPositions;

  SubstitutionExclusionsBuilder() {
    SubstitutionExclusions._defaults(this);
  }

  SubstitutionExclusionsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _everywhere = $v.everywhere;
      _atPositions = $v.atPositions?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SubstitutionExclusions other) {
    _$v = other as _$SubstitutionExclusions;
  }

  @override
  void update(void Function(SubstitutionExclusionsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SubstitutionExclusions build() => _build();

  _$SubstitutionExclusions _build() {
    _$SubstitutionExclusions _$result;
    try {
      _$result = _$v ??
          _$SubstitutionExclusions._(
            everywhere: everywhere,
            atPositions: _atPositions?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'atPositions';
        _atPositions?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SubstitutionExclusions', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
