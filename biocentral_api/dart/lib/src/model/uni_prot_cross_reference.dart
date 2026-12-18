//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'uni_prot_cross_reference.g.dart';

/// UniProtCrossReference
///
/// Properties:
/// * [database] - Database name, e.g. PDB
/// * [identifier] 
/// * [properties] - Additional fields, e.g. method, resolution, chains
@BuiltValue()
abstract class UniProtCrossReference implements Built<UniProtCrossReference, UniProtCrossReferenceBuilder> {
  /// Database name, e.g. PDB
  @BuiltValueField(wireName: r'database')
  String get database;

  @BuiltValueField(wireName: r'identifier')
  String get identifier;

  /// Additional fields, e.g. method, resolution, chains
  @BuiltValueField(wireName: r'properties')
  BuiltList<String>? get properties;

  UniProtCrossReference._();

  factory UniProtCrossReference([void updates(UniProtCrossReferenceBuilder b)]) = _$UniProtCrossReference;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UniProtCrossReferenceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UniProtCrossReference> get serializer => _$UniProtCrossReferenceSerializer();
}

class _$UniProtCrossReferenceSerializer implements PrimitiveSerializer<UniProtCrossReference> {
  @override
  final Iterable<Type> types = const [UniProtCrossReference, _$UniProtCrossReference];

  @override
  final String wireName = r'UniProtCrossReference';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UniProtCrossReference object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'database';
    yield serializers.serialize(
      object.database,
      specifiedType: const FullType(String),
    );
    yield r'identifier';
    yield serializers.serialize(
      object.identifier,
      specifiedType: const FullType(String),
    );
    if (object.properties != null) {
      yield r'properties';
      yield serializers.serialize(
        object.properties,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UniProtCrossReference object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UniProtCrossReferenceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'database':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.database = valueDes;
          break;
        case r'identifier':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.identifier = valueDes;
          break;
        case r'properties':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.properties.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UniProtCrossReference deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UniProtCrossReferenceBuilder();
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

