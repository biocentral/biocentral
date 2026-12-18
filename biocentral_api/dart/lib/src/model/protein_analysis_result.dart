//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/binding_result.dart';
import 'package:biocentral_api/src/model/per_sequence_class_output.dart';
import 'package:biocentral_api/src/model/secondary_structure_result.dart';
import 'package:biocentral_api/src/model/per_residue_class_output.dart';
import 'package:biocentral_api/src/model/per_residue_value_output.dart';
import 'package:biocentral_api/src/model/prot_param_result.dart';
import 'package:biocentral_api/src/model/uni_prot_result.dart';
import 'package:biocentral_api/src/model/perplexity_result.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'protein_analysis_result.g.dart';

/// Unified analysis of a single protein: all prediction models plus perplexity, one dedicated field per model.
///
/// Properties:
/// * [seqId] - Sequence id of the analyzed protein
/// * [sequence] - Analyzed sequence
/// * [perplexity] - Perplexity of the sequence (seq2perplexity only contains a single entry under seq_id)
/// * [protparam] - Physico-chemical parameters (ProtParam style)
/// * [uniprot] - UniProt annotations (ground truth) from the local Swiss-Prot database
/// * [conservation] 
/// * [secondaryStructure] 
/// * [binding] 
/// * [disorderSeth] 
/// * [disorderUdonpred] 
/// * [membraneTmbed] 
/// * [membraneLightAttention] 
/// * [subcellularLocalization] 
/// * [exotoxin] 
@BuiltValue()
abstract class ProteinAnalysisResult implements Built<ProteinAnalysisResult, ProteinAnalysisResultBuilder> {
  /// Sequence id of the analyzed protein
  @BuiltValueField(wireName: r'seq_id')
  String get seqId;

  /// Analyzed sequence
  @BuiltValueField(wireName: r'sequence')
  String get sequence;

  /// Perplexity of the sequence (seq2perplexity only contains a single entry under seq_id)
  @BuiltValueField(wireName: r'perplexity')
  PerplexityResult get perplexity;

  /// Physico-chemical parameters (ProtParam style)
  @BuiltValueField(wireName: r'protparam')
  ProtParamResult get protparam;

  /// UniProt annotations (ground truth) from the local Swiss-Prot database
  @BuiltValueField(wireName: r'uniprot')
  UniProtResult get uniprot;

  @BuiltValueField(wireName: r'conservation')
  PerResidueClassOutput get conservation;

  @BuiltValueField(wireName: r'secondary_structure')
  SecondaryStructureResult get secondaryStructure;

  @BuiltValueField(wireName: r'binding')
  BindingResult get binding;

  @BuiltValueField(wireName: r'disorder_seth')
  PerResidueValueOutput get disorderSeth;

  @BuiltValueField(wireName: r'disorder_udonpred')
  PerResidueValueOutput get disorderUdonpred;

  @BuiltValueField(wireName: r'membrane_tmbed')
  PerResidueClassOutput get membraneTmbed;

  @BuiltValueField(wireName: r'membrane_light_attention')
  PerSequenceClassOutput get membraneLightAttention;

  @BuiltValueField(wireName: r'subcellular_localization')
  PerSequenceClassOutput get subcellularLocalization;

  @BuiltValueField(wireName: r'exotoxin')
  PerSequenceClassOutput get exotoxin;

  ProteinAnalysisResult._();

  factory ProteinAnalysisResult([void updates(ProteinAnalysisResultBuilder b)]) = _$ProteinAnalysisResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProteinAnalysisResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProteinAnalysisResult> get serializer => _$ProteinAnalysisResultSerializer();
}

class _$ProteinAnalysisResultSerializer implements PrimitiveSerializer<ProteinAnalysisResult> {
  @override
  final Iterable<Type> types = const [ProteinAnalysisResult, _$ProteinAnalysisResult];

  @override
  final String wireName = r'ProteinAnalysisResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProteinAnalysisResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'seq_id';
    yield serializers.serialize(
      object.seqId,
      specifiedType: const FullType(String),
    );
    yield r'sequence';
    yield serializers.serialize(
      object.sequence,
      specifiedType: const FullType(String),
    );
    yield r'perplexity';
    yield serializers.serialize(
      object.perplexity,
      specifiedType: const FullType(PerplexityResult),
    );
    yield r'protparam';
    yield serializers.serialize(
      object.protparam,
      specifiedType: const FullType(ProtParamResult),
    );
    yield r'uniprot';
    yield serializers.serialize(
      object.uniprot,
      specifiedType: const FullType(UniProtResult),
    );
    yield r'conservation';
    yield serializers.serialize(
      object.conservation,
      specifiedType: const FullType(PerResidueClassOutput),
    );
    yield r'secondary_structure';
    yield serializers.serialize(
      object.secondaryStructure,
      specifiedType: const FullType(SecondaryStructureResult),
    );
    yield r'binding';
    yield serializers.serialize(
      object.binding,
      specifiedType: const FullType(BindingResult),
    );
    yield r'disorder_seth';
    yield serializers.serialize(
      object.disorderSeth,
      specifiedType: const FullType(PerResidueValueOutput),
    );
    yield r'disorder_udonpred';
    yield serializers.serialize(
      object.disorderUdonpred,
      specifiedType: const FullType(PerResidueValueOutput),
    );
    yield r'membrane_tmbed';
    yield serializers.serialize(
      object.membraneTmbed,
      specifiedType: const FullType(PerResidueClassOutput),
    );
    yield r'membrane_light_attention';
    yield serializers.serialize(
      object.membraneLightAttention,
      specifiedType: const FullType(PerSequenceClassOutput),
    );
    yield r'subcellular_localization';
    yield serializers.serialize(
      object.subcellularLocalization,
      specifiedType: const FullType(PerSequenceClassOutput),
    );
    yield r'exotoxin';
    yield serializers.serialize(
      object.exotoxin,
      specifiedType: const FullType(PerSequenceClassOutput),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProteinAnalysisResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProteinAnalysisResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'seq_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.seqId = valueDes;
          break;
        case r'sequence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sequence = valueDes;
          break;
        case r'perplexity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerplexityResult),
          ) as PerplexityResult;
          result.perplexity.replace(valueDes);
          break;
        case r'protparam':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ProtParamResult),
          ) as ProtParamResult;
          result.protparam.replace(valueDes);
          break;
        case r'uniprot':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UniProtResult),
          ) as UniProtResult;
          result.uniprot.replace(valueDes);
          break;
        case r'conservation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerResidueClassOutput),
          ) as PerResidueClassOutput;
          result.conservation.replace(valueDes);
          break;
        case r'secondary_structure':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SecondaryStructureResult),
          ) as SecondaryStructureResult;
          result.secondaryStructure.replace(valueDes);
          break;
        case r'binding':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BindingResult),
          ) as BindingResult;
          result.binding.replace(valueDes);
          break;
        case r'disorder_seth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerResidueValueOutput),
          ) as PerResidueValueOutput;
          result.disorderSeth.replace(valueDes);
          break;
        case r'disorder_udonpred':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerResidueValueOutput),
          ) as PerResidueValueOutput;
          result.disorderUdonpred.replace(valueDes);
          break;
        case r'membrane_tmbed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerResidueClassOutput),
          ) as PerResidueClassOutput;
          result.membraneTmbed.replace(valueDes);
          break;
        case r'membrane_light_attention':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerSequenceClassOutput),
          ) as PerSequenceClassOutput;
          result.membraneLightAttention.replace(valueDes);
          break;
        case r'subcellular_localization':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerSequenceClassOutput),
          ) as PerSequenceClassOutput;
          result.subcellularLocalization.replace(valueDes);
          break;
        case r'exotoxin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PerSequenceClassOutput),
          ) as PerSequenceClassOutput;
          result.exotoxin.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProteinAnalysisResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProteinAnalysisResultBuilder();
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

