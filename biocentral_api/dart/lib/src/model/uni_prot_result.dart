//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/uni_prot_entry.dart';
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/uni_prot_match_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'uni_prot_result.g.dart';

/// UniProt annotations for an analyzed protein. One sequence hash can map to multiple accessions, so there can be multiple entries.
///
/// Properties:
/// * [release] - UniProt release of the local database
/// * [matchedBy] 
/// * [entries] 
@BuiltValue()
abstract class UniProtResult implements Built<UniProtResult, UniProtResultBuilder> {
  /// UniProt release of the local database
  @BuiltValueField(wireName: r'release')
  String? get release;

  @BuiltValueField(wireName: r'matched_by')
  UniProtMatchType get matchedBy;
  // enum matchedByEnum {  accession,  sequence_hash,  };

  @BuiltValueField(wireName: r'entries')
  BuiltList<UniProtEntry> get entries;

  UniProtResult._();

  factory UniProtResult([void updates(UniProtResultBuilder b)]) = _$UniProtResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UniProtResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UniProtResult> get serializer => _$UniProtResultSerializer();
}

class _$UniProtResultSerializer implements PrimitiveSerializer<UniProtResult> {
  @override
  final Iterable<Type> types = const [UniProtResult, _$UniProtResult];

  @override
  final String wireName = r'UniProtResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UniProtResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.release != null) {
      yield r'release';
      yield serializers.serialize(
        object.release,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'matched_by';
    yield serializers.serialize(
      object.matchedBy,
      specifiedType: const FullType(UniProtMatchType),
    );
    yield r'entries';
    yield serializers.serialize(
      object.entries,
      specifiedType: const FullType(BuiltList, [FullType(UniProtEntry)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    UniProtResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UniProtResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'release':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.release = valueDes;
          break;
        case r'matched_by':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UniProtMatchType),
          ) as UniProtMatchType;
          result.matchedBy = valueDes;
          break;
        case r'entries':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(UniProtEntry)]),
          ) as BuiltList<UniProtEntry>;
          result.entries.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UniProtResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UniProtResultBuilder();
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

