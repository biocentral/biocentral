// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uni_prot_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UniProtResult extends UniProtResult {
  @override
  final String? release;
  @override
  final UniProtMatchType matchedBy;
  @override
  final BuiltList<UniProtEntry> entries;

  factory _$UniProtResult([void Function(UniProtResultBuilder)? updates]) =>
      (UniProtResultBuilder()..update(updates))._build();

  _$UniProtResult._(
      {this.release, required this.matchedBy, required this.entries})
      : super._();
  @override
  UniProtResult rebuild(void Function(UniProtResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UniProtResultBuilder toBuilder() => UniProtResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UniProtResult &&
        release == other.release &&
        matchedBy == other.matchedBy &&
        entries == other.entries;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, release.hashCode);
    _$hash = $jc(_$hash, matchedBy.hashCode);
    _$hash = $jc(_$hash, entries.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UniProtResult')
          ..add('release', release)
          ..add('matchedBy', matchedBy)
          ..add('entries', entries))
        .toString();
  }
}

class UniProtResultBuilder
    implements Builder<UniProtResult, UniProtResultBuilder> {
  _$UniProtResult? _$v;

  String? _release;
  String? get release => _$this._release;
  set release(String? release) => _$this._release = release;

  UniProtMatchType? _matchedBy;
  UniProtMatchType? get matchedBy => _$this._matchedBy;
  set matchedBy(UniProtMatchType? matchedBy) => _$this._matchedBy = matchedBy;

  ListBuilder<UniProtEntry>? _entries;
  ListBuilder<UniProtEntry> get entries =>
      _$this._entries ??= ListBuilder<UniProtEntry>();
  set entries(ListBuilder<UniProtEntry>? entries) => _$this._entries = entries;

  UniProtResultBuilder() {
    UniProtResult._defaults(this);
  }

  UniProtResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _release = $v.release;
      _matchedBy = $v.matchedBy;
      _entries = $v.entries.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UniProtResult other) {
    _$v = other as _$UniProtResult;
  }

  @override
  void update(void Function(UniProtResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UniProtResult build() => _build();

  _$UniProtResult _build() {
    _$UniProtResult _$result;
    try {
      _$result = _$v ??
          _$UniProtResult._(
            release: release,
            matchedBy: BuiltValueNullFieldError.checkNotNull(
                matchedBy, r'UniProtResult', 'matchedBy'),
            entries: entries.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'entries';
        entries.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UniProtResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
