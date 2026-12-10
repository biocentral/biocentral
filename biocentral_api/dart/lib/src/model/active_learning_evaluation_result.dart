//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/bootstrapped_metric.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'active_learning_evaluation_result.g.dart';

/// Bootstrapped metrics of a round's model on one set of variants
///
/// Properties:
/// * [target] - Set of variants the metrics were computed on. candidates: the round's candidates; picked: the candidates the round chose, both with the predictions the round ranked them by, in every simulation that predicts values. train: the variants the model was trained on; validation: its validation split; landscape: the landscape variants it has not seen, all predicted by the round's trained model, in engineering simulations with a model
/// * [iteration] - Round (one-indexed) of the model that was evaluated
/// * [nEvaluated] - Number of variants evaluated
/// * [metrics] - Metrics defined for the size of the evaluated set: mae, rmse, spearman and ndcg_k, and for the landscape precision_top_k (share of the k variants predicted best that are among the k best) and bias_top_k and mae_top_k (error on the k best). k is a number of variants or a percentage of the set, e.g. 10 or 10pct. The landscape also has mae_<to>_<group> and bias_<to>_<group>, the error on the variants within a range of mutational distances to the closest variant the model has seen (to is nearest_seen) or to the wildtype (to is wildtype), e.g. bias_nearest_seen_6-7 or mae_wildtype_10+. Ranges without a variant in them are left out
/// * [omitted] - Metrics that were asked for but are not in metrics: a cut-off at k needs at least k variants (a percentage cut-off at least one variant in the cut-off), Spearman at least 3, rankings need labels and predictions that vary, and results that are not finite are dropped
@BuiltValue()
abstract class ActiveLearningEvaluationResult implements Built<ActiveLearningEvaluationResult, ActiveLearningEvaluationResultBuilder> {
  /// Set of variants the metrics were computed on. candidates: the round's candidates; picked: the candidates the round chose, both with the predictions the round ranked them by, in every simulation that predicts values. train: the variants the model was trained on; validation: its validation split; landscape: the landscape variants it has not seen, all predicted by the round's trained model, in engineering simulations with a model
  @BuiltValueField(wireName: r'target')
  ActiveLearningEvaluationResultTargetEnum get target;
  // enum targetEnum {  train,  validation,  landscape,  candidates,  picked,  };

  /// Round (one-indexed) of the model that was evaluated
  @BuiltValueField(wireName: r'iteration')
  int get iteration;

  /// Number of variants evaluated
  @BuiltValueField(wireName: r'n_evaluated')
  int get nEvaluated;

  /// Metrics defined for the size of the evaluated set: mae, rmse, spearman and ndcg_k, and for the landscape precision_top_k (share of the k variants predicted best that are among the k best) and bias_top_k and mae_top_k (error on the k best). k is a number of variants or a percentage of the set, e.g. 10 or 10pct. The landscape also has mae_<to>_<group> and bias_<to>_<group>, the error on the variants within a range of mutational distances to the closest variant the model has seen (to is nearest_seen) or to the wildtype (to is wildtype), e.g. bias_nearest_seen_6-7 or mae_wildtype_10+. Ranges without a variant in them are left out
  @BuiltValueField(wireName: r'metrics')
  BuiltList<BootstrappedMetric> get metrics;

  /// Metrics that were asked for but are not in metrics: a cut-off at k needs at least k variants (a percentage cut-off at least one variant in the cut-off), Spearman at least 3, rankings need labels and predictions that vary, and results that are not finite are dropped
  @BuiltValueField(wireName: r'omitted')
  BuiltList<String>? get omitted;

  ActiveLearningEvaluationResult._();

  factory ActiveLearningEvaluationResult([void updates(ActiveLearningEvaluationResultBuilder b)]) = _$ActiveLearningEvaluationResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ActiveLearningEvaluationResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ActiveLearningEvaluationResult> get serializer => _$ActiveLearningEvaluationResultSerializer();
}

class _$ActiveLearningEvaluationResultSerializer implements PrimitiveSerializer<ActiveLearningEvaluationResult> {
  @override
  final Iterable<Type> types = const [ActiveLearningEvaluationResult, _$ActiveLearningEvaluationResult];

  @override
  final String wireName = r'ActiveLearningEvaluationResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ActiveLearningEvaluationResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'target';
    yield serializers.serialize(
      object.target,
      specifiedType: const FullType(ActiveLearningEvaluationResultTargetEnum),
    );
    yield r'iteration';
    yield serializers.serialize(
      object.iteration,
      specifiedType: const FullType(int),
    );
    yield r'n_evaluated';
    yield serializers.serialize(
      object.nEvaluated,
      specifiedType: const FullType(int),
    );
    yield r'metrics';
    yield serializers.serialize(
      object.metrics,
      specifiedType: const FullType(BuiltList, [FullType(BootstrappedMetric)]),
    );
    if (object.omitted != null) {
      yield r'omitted';
      yield serializers.serialize(
        object.omitted,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ActiveLearningEvaluationResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ActiveLearningEvaluationResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'target':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ActiveLearningEvaluationResultTargetEnum),
          ) as ActiveLearningEvaluationResultTargetEnum;
          result.target = valueDes;
          break;
        case r'iteration':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.iteration = valueDes;
          break;
        case r'n_evaluated':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.nEvaluated = valueDes;
          break;
        case r'metrics':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(BootstrappedMetric)]),
          ) as BuiltList<BootstrappedMetric>;
          result.metrics.replace(valueDes);
          break;
        case r'omitted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.omitted.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ActiveLearningEvaluationResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ActiveLearningEvaluationResultBuilder();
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

class ActiveLearningEvaluationResultTargetEnum extends EnumClass {

  /// Set of variants the metrics were computed on. candidates: the round's candidates; picked: the candidates the round chose, both with the predictions the round ranked them by, in every simulation that predicts values. train: the variants the model was trained on; validation: its validation split; landscape: the landscape variants it has not seen, all predicted by the round's trained model, in engineering simulations with a model
  @BuiltValueEnumConst(wireName: r'train')
  static const ActiveLearningEvaluationResultTargetEnum train = _$activeLearningEvaluationResultTargetEnum_train;
  /// Set of variants the metrics were computed on. candidates: the round's candidates; picked: the candidates the round chose, both with the predictions the round ranked them by, in every simulation that predicts values. train: the variants the model was trained on; validation: its validation split; landscape: the landscape variants it has not seen, all predicted by the round's trained model, in engineering simulations with a model
  @BuiltValueEnumConst(wireName: r'validation')
  static const ActiveLearningEvaluationResultTargetEnum validation = _$activeLearningEvaluationResultTargetEnum_validation;
  /// Set of variants the metrics were computed on. candidates: the round's candidates; picked: the candidates the round chose, both with the predictions the round ranked them by, in every simulation that predicts values. train: the variants the model was trained on; validation: its validation split; landscape: the landscape variants it has not seen, all predicted by the round's trained model, in engineering simulations with a model
  @BuiltValueEnumConst(wireName: r'landscape')
  static const ActiveLearningEvaluationResultTargetEnum landscape = _$activeLearningEvaluationResultTargetEnum_landscape;
  /// Set of variants the metrics were computed on. candidates: the round's candidates; picked: the candidates the round chose, both with the predictions the round ranked them by, in every simulation that predicts values. train: the variants the model was trained on; validation: its validation split; landscape: the landscape variants it has not seen, all predicted by the round's trained model, in engineering simulations with a model
  @BuiltValueEnumConst(wireName: r'candidates')
  static const ActiveLearningEvaluationResultTargetEnum candidates = _$activeLearningEvaluationResultTargetEnum_candidates;
  /// Set of variants the metrics were computed on. candidates: the round's candidates; picked: the candidates the round chose, both with the predictions the round ranked them by, in every simulation that predicts values. train: the variants the model was trained on; validation: its validation split; landscape: the landscape variants it has not seen, all predicted by the round's trained model, in engineering simulations with a model
  @BuiltValueEnumConst(wireName: r'picked')
  static const ActiveLearningEvaluationResultTargetEnum picked = _$activeLearningEvaluationResultTargetEnum_picked;

  static Serializer<ActiveLearningEvaluationResultTargetEnum> get serializer => _$activeLearningEvaluationResultTargetEnumSerializer;

  const ActiveLearningEvaluationResultTargetEnum._(String name): super(name);

  static BuiltSet<ActiveLearningEvaluationResultTargetEnum> get values => _$activeLearningEvaluationResultTargetEnumValues;
  static ActiveLearningEvaluationResultTargetEnum valueOf(String name) => _$activeLearningEvaluationResultTargetEnumValueOf(name);
}

