//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'protein_analysis_request.g.dart';

/// ProteinAnalysisRequest
///
/// Properties:
/// * [sequenceData] - Dictionary mapping sequence IDs to their amino acid sequence strings
/// * [plmName] - Name of the PLM to use for the perplexity calculation (default: ESM-2 650M)
@BuiltValue()
abstract class ProteinAnalysisRequest implements Built<ProteinAnalysisRequest, ProteinAnalysisRequestBuilder> {
  /// Dictionary mapping sequence IDs to their amino acid sequence strings
  @BuiltValueField(wireName: r'sequence_data')
  BuiltMap<String, String> get sequenceData;

  /// Name of the PLM to use for the perplexity calculation (default: ESM-2 650M)
  @BuiltValueField(wireName: r'plm_name')
  String? get plmName;

  ProteinAnalysisRequest._();

  factory ProteinAnalysisRequest([void updates(ProteinAnalysisRequestBuilder b)]) = _$ProteinAnalysisRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProteinAnalysisRequestBuilder b) => b
      ..plmName = 'facebook/esm2_t33_650M_UR50D';

  @BuiltValueSerializer(custom: true)
  static Serializer<ProteinAnalysisRequest> get serializer => _$ProteinAnalysisRequestSerializer();
}

class _$ProteinAnalysisRequestSerializer implements PrimitiveSerializer<ProteinAnalysisRequest> {
  @override
  final Iterable<Type> types = const [ProteinAnalysisRequest, _$ProteinAnalysisRequest];

  @override
  final String wireName = r'ProteinAnalysisRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProteinAnalysisRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'sequence_data';
    yield serializers.serialize(
      object.sequenceData,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
    );
    if (object.plmName != null) {
      yield r'plm_name';
      yield serializers.serialize(
        object.plmName,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ProteinAnalysisRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProteinAnalysisRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'sequence_data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
          ) as BuiltMap<String, String>;
          result.sequenceData.replace(valueDes);
          break;
        case r'plm_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.plmName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProteinAnalysisRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProteinAnalysisRequestBuilder();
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

