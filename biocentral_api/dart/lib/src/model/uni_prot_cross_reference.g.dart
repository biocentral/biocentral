// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uni_prot_cross_reference.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UniProtCrossReference extends UniProtCrossReference {
  @override
  final String database;
  @override
  final String identifier;
  @override
  final BuiltList<String>? properties;

  factory _$UniProtCrossReference(
          [void Function(UniProtCrossReferenceBuilder)? updates]) =>
      (UniProtCrossReferenceBuilder()..update(updates))._build();

  _$UniProtCrossReference._(
      {required this.database, required this.identifier, this.properties})
      : super._();
  @override
  UniProtCrossReference rebuild(
          void Function(UniProtCrossReferenceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UniProtCrossReferenceBuilder toBuilder() =>
      UniProtCrossReferenceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UniProtCrossReference &&
        database == other.database &&
        identifier == other.identifier &&
        properties == other.properties;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, database.hashCode);
    _$hash = $jc(_$hash, identifier.hashCode);
    _$hash = $jc(_$hash, properties.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UniProtCrossReference')
          ..add('database', database)
          ..add('identifier', identifier)
          ..add('properties', properties))
        .toString();
  }
}

class UniProtCrossReferenceBuilder
    implements Builder<UniProtCrossReference, UniProtCrossReferenceBuilder> {
  _$UniProtCrossReference? _$v;

  String? _database;
  String? get database => _$this._database;
  set database(String? database) => _$this._database = database;

  String? _identifier;
  String? get identifier => _$this._identifier;
  set identifier(String? identifier) => _$this._identifier = identifier;

  ListBuilder<String>? _properties;
  ListBuilder<String> get properties =>
      _$this._properties ??= ListBuilder<String>();
  set properties(ListBuilder<String>? properties) =>
      _$this._properties = properties;

  UniProtCrossReferenceBuilder() {
    UniProtCrossReference._defaults(this);
  }

  UniProtCrossReferenceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _database = $v.database;
      _identifier = $v.identifier;
      _properties = $v.properties?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UniProtCrossReference other) {
    _$v = other as _$UniProtCrossReference;
  }

  @override
  void update(void Function(UniProtCrossReferenceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UniProtCrossReference build() => _build();

  _$UniProtCrossReference _build() {
    _$UniProtCrossReference _$result;
    try {
      _$result = _$v ??
          _$UniProtCrossReference._(
            database: BuiltValueNullFieldError.checkNotNull(
                database, r'UniProtCrossReference', 'database'),
            identifier: BuiltValueNullFieldError.checkNotNull(
                identifier, r'UniProtCrossReference', 'identifier'),
            properties: _properties?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'properties';
        _properties?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UniProtCrossReference', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
