// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uni_prot_entry.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UniProtEntry extends UniProtEntry {
  @override
  final String accession;
  @override
  final BuiltList<String>? secondaryAccessions;
  @override
  final String entryName;
  @override
  final String? proteinName;
  @override
  final String? geneName;
  @override
  final String? organism;
  @override
  final int? taxonomyId;
  @override
  final String sequence;
  @override
  final BuiltList<UniProtFeature>? features;
  @override
  final BuiltList<AnnotatedVariant>? variants;
  @override
  final BuiltList<UniProtComment>? comments;
  @override
  final BuiltList<String>? keywords;
  @override
  final BuiltList<UniProtCrossReference>? crossReferences;

  factory _$UniProtEntry([void Function(UniProtEntryBuilder)? updates]) =>
      (UniProtEntryBuilder()..update(updates))._build();

  _$UniProtEntry._(
      {required this.accession,
      this.secondaryAccessions,
      required this.entryName,
      this.proteinName,
      this.geneName,
      this.organism,
      this.taxonomyId,
      required this.sequence,
      this.features,
      this.variants,
      this.comments,
      this.keywords,
      this.crossReferences})
      : super._();
  @override
  UniProtEntry rebuild(void Function(UniProtEntryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UniProtEntryBuilder toBuilder() => UniProtEntryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UniProtEntry &&
        accession == other.accession &&
        secondaryAccessions == other.secondaryAccessions &&
        entryName == other.entryName &&
        proteinName == other.proteinName &&
        geneName == other.geneName &&
        organism == other.organism &&
        taxonomyId == other.taxonomyId &&
        sequence == other.sequence &&
        features == other.features &&
        variants == other.variants &&
        comments == other.comments &&
        keywords == other.keywords &&
        crossReferences == other.crossReferences;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accession.hashCode);
    _$hash = $jc(_$hash, secondaryAccessions.hashCode);
    _$hash = $jc(_$hash, entryName.hashCode);
    _$hash = $jc(_$hash, proteinName.hashCode);
    _$hash = $jc(_$hash, geneName.hashCode);
    _$hash = $jc(_$hash, organism.hashCode);
    _$hash = $jc(_$hash, taxonomyId.hashCode);
    _$hash = $jc(_$hash, sequence.hashCode);
    _$hash = $jc(_$hash, features.hashCode);
    _$hash = $jc(_$hash, variants.hashCode);
    _$hash = $jc(_$hash, comments.hashCode);
    _$hash = $jc(_$hash, keywords.hashCode);
    _$hash = $jc(_$hash, crossReferences.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UniProtEntry')
          ..add('accession', accession)
          ..add('secondaryAccessions', secondaryAccessions)
          ..add('entryName', entryName)
          ..add('proteinName', proteinName)
          ..add('geneName', geneName)
          ..add('organism', organism)
          ..add('taxonomyId', taxonomyId)
          ..add('sequence', sequence)
          ..add('features', features)
          ..add('variants', variants)
          ..add('comments', comments)
          ..add('keywords', keywords)
          ..add('crossReferences', crossReferences))
        .toString();
  }
}

class UniProtEntryBuilder
    implements Builder<UniProtEntry, UniProtEntryBuilder> {
  _$UniProtEntry? _$v;

  String? _accession;
  String? get accession => _$this._accession;
  set accession(String? accession) => _$this._accession = accession;

  ListBuilder<String>? _secondaryAccessions;
  ListBuilder<String> get secondaryAccessions =>
      _$this._secondaryAccessions ??= ListBuilder<String>();
  set secondaryAccessions(ListBuilder<String>? secondaryAccessions) =>
      _$this._secondaryAccessions = secondaryAccessions;

  String? _entryName;
  String? get entryName => _$this._entryName;
  set entryName(String? entryName) => _$this._entryName = entryName;

  String? _proteinName;
  String? get proteinName => _$this._proteinName;
  set proteinName(String? proteinName) => _$this._proteinName = proteinName;

  String? _geneName;
  String? get geneName => _$this._geneName;
  set geneName(String? geneName) => _$this._geneName = geneName;

  String? _organism;
  String? get organism => _$this._organism;
  set organism(String? organism) => _$this._organism = organism;

  int? _taxonomyId;
  int? get taxonomyId => _$this._taxonomyId;
  set taxonomyId(int? taxonomyId) => _$this._taxonomyId = taxonomyId;

  String? _sequence;
  String? get sequence => _$this._sequence;
  set sequence(String? sequence) => _$this._sequence = sequence;

  ListBuilder<UniProtFeature>? _features;
  ListBuilder<UniProtFeature> get features =>
      _$this._features ??= ListBuilder<UniProtFeature>();
  set features(ListBuilder<UniProtFeature>? features) =>
      _$this._features = features;

  ListBuilder<AnnotatedVariant>? _variants;
  ListBuilder<AnnotatedVariant> get variants =>
      _$this._variants ??= ListBuilder<AnnotatedVariant>();
  set variants(ListBuilder<AnnotatedVariant>? variants) =>
      _$this._variants = variants;

  ListBuilder<UniProtComment>? _comments;
  ListBuilder<UniProtComment> get comments =>
      _$this._comments ??= ListBuilder<UniProtComment>();
  set comments(ListBuilder<UniProtComment>? comments) =>
      _$this._comments = comments;

  ListBuilder<String>? _keywords;
  ListBuilder<String> get keywords =>
      _$this._keywords ??= ListBuilder<String>();
  set keywords(ListBuilder<String>? keywords) => _$this._keywords = keywords;

  ListBuilder<UniProtCrossReference>? _crossReferences;
  ListBuilder<UniProtCrossReference> get crossReferences =>
      _$this._crossReferences ??= ListBuilder<UniProtCrossReference>();
  set crossReferences(ListBuilder<UniProtCrossReference>? crossReferences) =>
      _$this._crossReferences = crossReferences;

  UniProtEntryBuilder() {
    UniProtEntry._defaults(this);
  }

  UniProtEntryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accession = $v.accession;
      _secondaryAccessions = $v.secondaryAccessions?.toBuilder();
      _entryName = $v.entryName;
      _proteinName = $v.proteinName;
      _geneName = $v.geneName;
      _organism = $v.organism;
      _taxonomyId = $v.taxonomyId;
      _sequence = $v.sequence;
      _features = $v.features?.toBuilder();
      _variants = $v.variants?.toBuilder();
      _comments = $v.comments?.toBuilder();
      _keywords = $v.keywords?.toBuilder();
      _crossReferences = $v.crossReferences?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UniProtEntry other) {
    _$v = other as _$UniProtEntry;
  }

  @override
  void update(void Function(UniProtEntryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UniProtEntry build() => _build();

  _$UniProtEntry _build() {
    _$UniProtEntry _$result;
    try {
      _$result = _$v ??
          _$UniProtEntry._(
            accession: BuiltValueNullFieldError.checkNotNull(
                accession, r'UniProtEntry', 'accession'),
            secondaryAccessions: _secondaryAccessions?.build(),
            entryName: BuiltValueNullFieldError.checkNotNull(
                entryName, r'UniProtEntry', 'entryName'),
            proteinName: proteinName,
            geneName: geneName,
            organism: organism,
            taxonomyId: taxonomyId,
            sequence: BuiltValueNullFieldError.checkNotNull(
                sequence, r'UniProtEntry', 'sequence'),
            features: _features?.build(),
            variants: _variants?.build(),
            comments: _comments?.build(),
            keywords: _keywords?.build(),
            crossReferences: _crossReferences?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'secondaryAccessions';
        _secondaryAccessions?.build();

        _$failedField = 'features';
        _features?.build();
        _$failedField = 'variants';
        _variants?.build();
        _$failedField = 'comments';
        _comments?.build();
        _$failedField = 'keywords';
        _keywords?.build();
        _$failedField = 'crossReferences';
        _crossReferences?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UniProtEntry', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
