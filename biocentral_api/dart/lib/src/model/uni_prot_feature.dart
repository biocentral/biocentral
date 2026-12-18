//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'uni_prot_feature.g.dart';

/// A UniProt sequence feature, positions are 1-based and inclusive (UniProt numbering)
///
/// Properties:
/// * [type] - UniProt feature type, e.g. SIGNAL, DOMAIN, BINDING, HELIX
/// * [start] 
/// * [end] 
/// * [description] - UniProt note, e.g. 'G -> A (in dbSNP:rs1)' for variants
/// * [featureId] - UniProt feature identifier, e.g. VAR_000001
/// * [evidence] - Evidence codes (ECO)
/// * [original] - Original residue(s), parsed for VARIANT and MUTAGEN
/// * [variation] - Replacement residue(s), parsed for VARIANT and MUTAGEN
@BuiltValue()
abstract class UniProtFeature implements Built<UniProtFeature, UniProtFeatureBuilder> {
  /// UniProt feature type, e.g. SIGNAL, DOMAIN, BINDING, HELIX
  @BuiltValueField(wireName: r'type')
  String get type;

  @BuiltValueField(wireName: r'start')
  int get start;

  @BuiltValueField(wireName: r'end')
  int get end;

  /// UniProt note, e.g. 'G -> A (in dbSNP:rs1)' for variants
  @BuiltValueField(wireName: r'description')
  String? get description;

  /// UniProt feature identifier, e.g. VAR_000001
  @BuiltValueField(wireName: r'feature_id')
  String? get featureId;

  /// Evidence codes (ECO)
  @BuiltValueField(wireName: r'evidence')
  String? get evidence;

  /// Original residue(s), parsed for VARIANT and MUTAGEN
  @BuiltValueField(wireName: r'original')
  String? get original;

  /// Replacement residue(s), parsed for VARIANT and MUTAGEN
  @BuiltValueField(wireName: r'variation')
  String? get variation;

  UniProtFeature._();

  factory UniProtFeature([void updates(UniProtFeatureBuilder b)]) = _$UniProtFeature;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UniProtFeatureBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UniProtFeature> get serializer => _$UniProtFeatureSerializer();
}

class _$UniProtFeatureSerializer implements PrimitiveSerializer<UniProtFeature> {
  @override
  final Iterable<Type> types = const [UniProtFeature, _$UniProtFeature];

  @override
  final String wireName = r'UniProtFeature';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UniProtFeature object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(String),
    );
    yield r'start';
    yield serializers.serialize(
      object.start,
      specifiedType: const FullType(int),
    );
    yield r'end';
    yield serializers.serialize(
      object.end,
      specifiedType: const FullType(int),
    );
    if (object.description != null) {
      yield r'description';
      yield serializers.serialize(
        object.description,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.featureId != null) {
      yield r'feature_id';
      yield serializers.serialize(
        object.featureId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.evidence != null) {
      yield r'evidence';
      yield serializers.serialize(
        object.evidence,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.original != null) {
      yield r'original';
      yield serializers.serialize(
        object.original,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.variation != null) {
      yield r'variation';
      yield serializers.serialize(
        object.variation,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UniProtFeature object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UniProtFeatureBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.type = valueDes;
          break;
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.start = valueDes;
          break;
        case r'end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.end = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.description = valueDes;
          break;
        case r'feature_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.featureId = valueDes;
          break;
        case r'evidence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.evidence = valueDes;
          break;
        case r'original':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.original = valueDes;
          break;
        case r'variation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.variation = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UniProtFeature deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UniProtFeatureBuilder();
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

