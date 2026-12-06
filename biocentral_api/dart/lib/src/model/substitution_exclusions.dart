//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'substitution_exclusions.g.dart';

/// Residues the generator must not introduce, a compact alternative to allowed_substitutions
///
/// Properties:
/// * [everywhere] - Residues excluded at every position, e.g. 'CP'
/// * [atPositions] - Residues excluded at single one-indexed positions, e.g. {15: 'W'}
@BuiltValue()
abstract class SubstitutionExclusions implements Built<SubstitutionExclusions, SubstitutionExclusionsBuilder> {
  /// Residues excluded at every position, e.g. 'CP'
  @BuiltValueField(wireName: r'everywhere')
  String? get everywhere;

  /// Residues excluded at single one-indexed positions, e.g. {15: 'W'}
  @BuiltValueField(wireName: r'at_positions')
  BuiltMap<String, String>? get atPositions;

  SubstitutionExclusions._();

  factory SubstitutionExclusions([void updates(SubstitutionExclusionsBuilder b)]) = _$SubstitutionExclusions;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SubstitutionExclusionsBuilder b) => b
      ..everywhere = '';

  @BuiltValueSerializer(custom: true)
  static Serializer<SubstitutionExclusions> get serializer => _$SubstitutionExclusionsSerializer();
}

class _$SubstitutionExclusionsSerializer implements PrimitiveSerializer<SubstitutionExclusions> {
  @override
  final Iterable<Type> types = const [SubstitutionExclusions, _$SubstitutionExclusions];

  @override
  final String wireName = r'SubstitutionExclusions';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SubstitutionExclusions object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.everywhere != null) {
      yield r'everywhere';
      yield serializers.serialize(
        object.everywhere,
        specifiedType: const FullType(String),
      );
    }
    if (object.atPositions != null) {
      yield r'at_positions';
      yield serializers.serialize(
        object.atPositions,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SubstitutionExclusions object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SubstitutionExclusionsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'everywhere':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.everywhere = valueDes;
          break;
        case r'at_positions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltMap, [FullType(String), FullType(String)]),
          ) as BuiltMap<String, String>?;
          if (valueDes == null) continue;
          result.atPositions.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SubstitutionExclusions deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SubstitutionExclusionsBuilder();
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

