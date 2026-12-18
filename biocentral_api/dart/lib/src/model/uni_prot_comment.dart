//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'uni_prot_comment.g.dart';

/// UniProtComment
///
/// Properties:
/// * [topic] - Comment topic, e.g. FUNCTION, SUBCELLULAR LOCATION, PTM
/// * [text] 
@BuiltValue()
abstract class UniProtComment implements Built<UniProtComment, UniProtCommentBuilder> {
  /// Comment topic, e.g. FUNCTION, SUBCELLULAR LOCATION, PTM
  @BuiltValueField(wireName: r'topic')
  String get topic;

  @BuiltValueField(wireName: r'text')
  String get text;

  UniProtComment._();

  factory UniProtComment([void updates(UniProtCommentBuilder b)]) = _$UniProtComment;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UniProtCommentBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UniProtComment> get serializer => _$UniProtCommentSerializer();
}

class _$UniProtCommentSerializer implements PrimitiveSerializer<UniProtComment> {
  @override
  final Iterable<Type> types = const [UniProtComment, _$UniProtComment];

  @override
  final String wireName = r'UniProtComment';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UniProtComment object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'topic';
    yield serializers.serialize(
      object.topic,
      specifiedType: const FullType(String),
    );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    UniProtComment object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UniProtCommentBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'topic':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.topic = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UniProtComment deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UniProtCommentBuilder();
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

