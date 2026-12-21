//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/uni_prot_feature.dart';
import 'package:biocentral_api/src/model/annotated_variant.dart';
import 'package:biocentral_api/src/model/uni_prot_cross_reference.dart';
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/uni_prot_comment.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'uni_prot_entry.g.dart';

/// A single Swiss-Prot entry
///
/// Properties:
/// * [accession] - Primary accession
/// * [secondaryAccessions] 
/// * [entryName] 
/// * [proteinName] 
/// * [geneName] 
/// * [organism] 
/// * [taxonomyId] 
/// * [sequence] 
/// * [features] 
/// * [variants] - Single-residue substitutions of the VARIANT (natural) and MUTAGEN (experimental) features, one per substitution, with the effect classified from the annotation
/// * [comments] 
/// * [keywords] 
/// * [crossReferences] 
@BuiltValue()
abstract class UniProtEntry implements Built<UniProtEntry, UniProtEntryBuilder> {
  /// Primary accession
  @BuiltValueField(wireName: r'accession')
  String get accession;

  @BuiltValueField(wireName: r'secondary_accessions')
  BuiltList<String>? get secondaryAccessions;

  @BuiltValueField(wireName: r'entry_name')
  String get entryName;

  @BuiltValueField(wireName: r'protein_name')
  String? get proteinName;

  @BuiltValueField(wireName: r'gene_name')
  String? get geneName;

  @BuiltValueField(wireName: r'organism')
  String? get organism;

  @BuiltValueField(wireName: r'taxonomy_id')
  int? get taxonomyId;

  @BuiltValueField(wireName: r'sequence')
  String get sequence;

  @BuiltValueField(wireName: r'features')
  BuiltList<UniProtFeature>? get features;

  /// Single-residue substitutions of the VARIANT (natural) and MUTAGEN (experimental) features, one per substitution, with the effect classified from the annotation
  @BuiltValueField(wireName: r'variants')
  BuiltList<AnnotatedVariant>? get variants;

  @BuiltValueField(wireName: r'comments')
  BuiltList<UniProtComment>? get comments;

  @BuiltValueField(wireName: r'keywords')
  BuiltList<String>? get keywords;

  @BuiltValueField(wireName: r'cross_references')
  BuiltList<UniProtCrossReference>? get crossReferences;

  UniProtEntry._();

  factory UniProtEntry([void updates(UniProtEntryBuilder b)]) = _$UniProtEntry;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UniProtEntryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UniProtEntry> get serializer => _$UniProtEntrySerializer();
}

class _$UniProtEntrySerializer implements PrimitiveSerializer<UniProtEntry> {
  @override
  final Iterable<Type> types = const [UniProtEntry, _$UniProtEntry];

  @override
  final String wireName = r'UniProtEntry';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UniProtEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accession';
    yield serializers.serialize(
      object.accession,
      specifiedType: const FullType(String),
    );
    if (object.secondaryAccessions != null) {
      yield r'secondary_accessions';
      yield serializers.serialize(
        object.secondaryAccessions,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    yield r'entry_name';
    yield serializers.serialize(
      object.entryName,
      specifiedType: const FullType(String),
    );
    if (object.proteinName != null) {
      yield r'protein_name';
      yield serializers.serialize(
        object.proteinName,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.geneName != null) {
      yield r'gene_name';
      yield serializers.serialize(
        object.geneName,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.organism != null) {
      yield r'organism';
      yield serializers.serialize(
        object.organism,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.taxonomyId != null) {
      yield r'taxonomy_id';
      yield serializers.serialize(
        object.taxonomyId,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'sequence';
    yield serializers.serialize(
      object.sequence,
      specifiedType: const FullType(String),
    );
    if (object.features != null) {
      yield r'features';
      yield serializers.serialize(
        object.features,
        specifiedType: const FullType(BuiltList, [FullType(UniProtFeature)]),
      );
    }
    if (object.variants != null) {
      yield r'variants';
      yield serializers.serialize(
        object.variants,
        specifiedType: const FullType(BuiltList, [FullType(AnnotatedVariant)]),
      );
    }
    if (object.comments != null) {
      yield r'comments';
      yield serializers.serialize(
        object.comments,
        specifiedType: const FullType(BuiltList, [FullType(UniProtComment)]),
      );
    }
    if (object.keywords != null) {
      yield r'keywords';
      yield serializers.serialize(
        object.keywords,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.crossReferences != null) {
      yield r'cross_references';
      yield serializers.serialize(
        object.crossReferences,
        specifiedType: const FullType(BuiltList, [FullType(UniProtCrossReference)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UniProtEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UniProtEntryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'accession':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accession = valueDes;
          break;
        case r'secondary_accessions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.secondaryAccessions.replace(valueDes);
          break;
        case r'entry_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.entryName = valueDes;
          break;
        case r'protein_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.proteinName = valueDes;
          break;
        case r'gene_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.geneName = valueDes;
          break;
        case r'organism':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.organism = valueDes;
          break;
        case r'taxonomy_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.taxonomyId = valueDes;
          break;
        case r'sequence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sequence = valueDes;
          break;
        case r'features':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(UniProtFeature)]),
          ) as BuiltList<UniProtFeature>?;
          if (valueDes == null) continue;
          result.features.replace(valueDes);
          break;
        case r'variants':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(AnnotatedVariant)]),
          ) as BuiltList<AnnotatedVariant>?;
          if (valueDes == null) continue;
          result.variants.replace(valueDes);
          break;
        case r'comments':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(UniProtComment)]),
          ) as BuiltList<UniProtComment>?;
          if (valueDes == null) continue;
          result.comments.replace(valueDes);
          break;
        case r'keywords':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.keywords.replace(valueDes);
          break;
        case r'cross_references':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(UniProtCrossReference)]),
          ) as BuiltList<UniProtCrossReference>?;
          if (valueDes == null) continue;
          result.crossReferences.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UniProtEntry deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UniProtEntryBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

