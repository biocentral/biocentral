import 'package:biocentral_api/biocentral_api.dart';
import 'package:biocentral_api/src/serializers.dart';
import 'package:built_collection/built_collection.dart';

import '../model/active_learning_screening_campaign_config.dart';
import '../model/active_learning_screening_iteration_config.dart';
import '../model/active_learning_engineering_campaign_config.dart';
import '../model/active_learning_engineering_iteration_config.dart';
import '../model/active_learning_iteration_result.dart';
import '../model/active_learning_model_type.dart';
import '../model/active_learning_optimization_mode.dart';
import '../model/active_learning_result.dart';
import '../model/sequence_data.dart';
import '../model/biotrainer_model_result.dart';
import '../model/training_result.dart';
import '../model/test_result.dart';
import '../model/derived_values.dart';
import '../model/biotrainer_prediction.dart';
import '../model/bootstrapped_metric.dart';
import '../model/biotrainer_inference_result.dart';
import '../model/epoch_metrics.dart';
import '../model/embedding_stats.dart';

extension SequenceDataSerial on SequenceData {
  // TODO Optimize to take up less space when saving
  Map<String, dynamic> serialize() {
    return {
      'seq_id': seqId,
      'seq': seq,
      'set': set_,
      'label': label,
      'mask': mask,
      'embedding': embedding,
    };
  }

  static SequenceData deserialize(Map<String, dynamic> jsonMap) {
    return SequenceData((b) => b
      ..seqId = jsonMap['seq_id'] as String
      ..seq = jsonMap['seq'] as String
      ..set_ = jsonMap['set'] as String
      ..label = jsonMap['label'] as String?
      ..mask = jsonMap['mask'] as String?
      ..embedding = jsonMap['embedding']);
  }
}

extension MutationSerial on Mutation {
  Map<String, dynamic> serialize() {
    return {
      'wt': wt,
      'position': position,
      'mt': mt,
      'one_indexed': oneIndexed,
    };
  }

  static Mutation deserialize(Map<String, dynamic> jsonMap) {
    return Mutation((b) => b
      ..wt = jsonMap['wt'] as String
      ..position = jsonMap['position'] as int
      ..mt = jsonMap['mt'] as String
      ..oneIndexed = jsonMap['one_indexed'] as bool?);
  }
}

extension SubstitutionExclusionsSerial on SubstitutionExclusions {
  Map<String, dynamic> serialize() {
    return {
      'everywhere': everywhere,
      'atPositions': atPositions?.toMap(),
    };
  }

  static SubstitutionExclusions deserialize(Map<String, dynamic> jsonMap) {
    return SubstitutionExclusions((b) => b
      ..everywhere = jsonMap['everywhere'] as String?
      ..atPositions = jsonMap['atPositions'] != null
          ? MapBuilder<String, String>(Map<String, String>.from(jsonMap['atPositions'] as Map))
          : null);
  }
}

extension BiotrainerModelResultSerial on BiotrainerModelResult {
  Map<String, dynamic> serialize() {
    return standardSerializers.serializeWith(BiotrainerModelResult.serializer, this) as Map<String, dynamic>;
  }

  static BiotrainerModelResult? deserialize(Map<String, dynamic> jsonMap) {
    return standardSerializers.deserializeWith(BiotrainerModelResult.serializer, jsonMap);
  }
}

extension TrainingResultSerial on TrainingResult {
  Map<String, dynamic> serialize() {
    return standardSerializers.serializeWith(TrainingResult.serializer, this) as Map<String, dynamic>;
  }

  static TrainingResult deserialize(Map<String, dynamic> jsonMap) {
    return standardSerializers.deserializeWith(TrainingResult.serializer, jsonMap)!;
  }
}

extension TestResultSerial on TestResult {
  Map<String, dynamic> serialize() {
    return standardSerializers.serializeWith(TestResult.serializer, this) as Map<String, dynamic>;
  }

  static TestResult deserialize(Map<String, dynamic> jsonMap) {
    return standardSerializers.deserializeWith(TestResult.serializer, jsonMap)!;
  }
}

extension DerivedValuesSerial on DerivedValues {
  Map<String, dynamic> serialize() {
    return standardSerializers.serializeWith(DerivedValues.serializer, this) as Map<String, dynamic>;
  }

  static DerivedValues deserialize(Map<String, dynamic> jsonMap) {
    return standardSerializers.deserializeWith(DerivedValues.serializer, jsonMap)!;
  }
}

extension BiotrainerPredictionSerial on BiotrainerPrediction {
  Map<String, dynamic> serialize() {
    return standardSerializers.serializeWith(BiotrainerPrediction.serializer, this) as Map<String, dynamic>;
  }

  static BiotrainerPrediction deserialize(Map<String, dynamic> jsonMap) {
    return standardSerializers.deserializeWith(BiotrainerPrediction.serializer, jsonMap)!;
  }
}

extension ProjectionResultSerial on ProjectionResult {
  Map<String, dynamic> serialize() {
    return standardSerializers.serializeWith(ProjectionResult.serializer, this) as Map<String, dynamic>;
  }

  static ProjectionResult deserialize(Map<String, dynamic> jsonMap) {
    return standardSerializers.deserializeWith(ProjectionResult.serializer, jsonMap)!;
  }
}

extension BootstrappedMetricSerial on BootstrappedMetric {
  Map<String, dynamic> serialize() {
    return standardSerializers.serializeWith(BootstrappedMetric.serializer, this) as Map<String, dynamic>;
  }

  static BootstrappedMetric deserialize(Map<String, dynamic> jsonMap) {
    return standardSerializers.deserializeWith(BootstrappedMetric.serializer, jsonMap)!;
  }
}

extension BiotrainerInferenceResultSerial on BiotrainerInferenceResult {
  Map<String, dynamic> serialize() {
    return standardSerializers.serializeWith(BiotrainerInferenceResult.serializer, this) as Map<String, dynamic>;
  }

  static BiotrainerInferenceResult deserialize(Map<String, dynamic> jsonMap) {
    return standardSerializers.deserializeWith(BiotrainerInferenceResult.serializer, jsonMap)!;
  }
}

extension EpochMetricsSerial on EpochMetrics {
  Map<String, dynamic> serialize() {
    return standardSerializers.serializeWith(EpochMetrics.serializer, this) as Map<String, dynamic>;
  }

  static EpochMetrics deserialize(Map<String, dynamic> jsonMap) {
    return standardSerializers.deserializeWith(EpochMetrics.serializer, jsonMap)!;
  }
}

extension EmbeddingStatsSerial on EmbeddingStats {
  Map<String, dynamic> serialize() {
    return standardSerializers.serializeWith(EmbeddingStats.serializer, this) as Map<String, dynamic>;
  }

  static EmbeddingStats deserialize(Map<String, dynamic> jsonMap) {
    return standardSerializers.deserializeWith(EmbeddingStats.serializer, jsonMap)!;
  }
}

extension ALScreeningCampaignConfigSerial on ActiveLearningScreeningCampaignConfig {
  Map<String, dynamic> serialize() {
    return {
      'name': name,
      'embedderName': embedderName,
      'modelType': modelType.name,
      'optimizationMode': optimizationMode.name,
      'seed': seed,
      'targetLb': targetLb,
      'targetUb': targetUb,
      'targetValue': targetValue,
      'discreteTargets': discreteTargets?.toList(),
    };
  }

  static ActiveLearningScreeningCampaignConfig deserialize(Map<String, dynamic> jsonMap) {
    return ActiveLearningScreeningCampaignConfig((b) => b
      ..name = jsonMap['name'] as String
      ..embedderName = jsonMap['embedderName'] as String
      ..modelType = ActiveLearningModelType.valueOf(jsonMap['modelType'] as String)
      ..optimizationMode = ActiveLearningOptimizationMode.valueOf(jsonMap['optimizationMode'] as String)
      ..seed = jsonMap['seed'] as int?
      ..targetLb = jsonMap['targetLb'] as num?
      ..targetUb = jsonMap['targetUb'] as num?
      ..targetValue = jsonMap['targetValue'] as num?
      ..discreteTargets = jsonMap['discreteTargets'] != null
          ? ListBuilder<String>(List<String>.from(jsonMap['discreteTargets'] as List))
          : null);
  }
}

extension ALScreeningIterationConfigSerial on ActiveLearningScreeningIterationConfig {
  Map<String, dynamic> serialize() {
    return {
      'iteration': iteration,
      'iteration_data': iterationData.map((data) => data.serialize()).toList(),
      'coefficient': coefficient,
      'n_suggestions': nSuggestions,
    };
  }

  static ActiveLearningScreeningIterationConfig deserialize(Map<String, dynamic> jsonMap) {
    return ActiveLearningScreeningIterationConfig((b) => b
      ..iteration = jsonMap['iteration'] as int
      ..iterationData = ListBuilder<SequenceData>(
          (jsonMap['iteration_data'] as List).map((e) => SequenceDataSerial.deserialize(e as Map<String, dynamic>)))
      ..coefficient = jsonMap['coefficient'] as num
      ..nSuggestions = jsonMap['n_suggestions'] as int);
  }
}

extension EngineeringCampaignConfigSerial on ActiveLearningEngineeringCampaignConfig {
  Map<String, dynamic> serialize() {
    return {
      'name': name,
      'embedderName': embedderName,
      'modelType': modelType.name,
      'optimizationMode': optimizationMode.name,
      'seed': seed,
      'wildtypeSequence': wildtypeSequence,
      'useDeltaEmbeddings': useDeltaEmbeddings,
      'allowedSubstitutions': allowedSubstitutions?.map((mutation) => mutation.serialize()).toList(),
      'excludedSubstitutions': excludedSubstitutions?.serialize(),
    };
  }

  static ActiveLearningEngineeringCampaignConfig deserialize(Map<String, dynamic> jsonMap) {
    return ActiveLearningEngineeringCampaignConfig((b) => b
      ..name = jsonMap['name'] as String
      ..embedderName = jsonMap['embedderName'] as String
      ..modelType = ActiveLearningModelType.valueOf(jsonMap['modelType'] as String)
      ..optimizationMode = ActiveLearningOptimizationMode.valueOf(jsonMap['optimizationMode'] as String)
      ..seed = jsonMap['seed'] as int?
      ..wildtypeSequence = jsonMap['wildtypeSequence'] as String
      ..useDeltaEmbeddings = jsonMap['useDeltaEmbeddings'] as bool?
      ..allowedSubstitutions = jsonMap['allowedSubstitutions'] != null
          ? ListBuilder<Mutation>((jsonMap['allowedSubstitutions'] as List)
              .map((e) => MutationSerial.deserialize(e as Map<String, dynamic>)))
          : null
      ..excludedSubstitutions = jsonMap['excludedSubstitutions'] != null
          ? SubstitutionExclusionsSerial.deserialize(jsonMap['excludedSubstitutions'] as Map<String, dynamic>)
              .toBuilder()
          : null);
  }
}

extension EngineeringIterationConfigSerial on ActiveLearningEngineeringIterationConfig {
  Map<String, dynamic> serialize() {
    return {
      'iteration': iteration,
      'baseSequences': baseSequences?.toList(),
      'trainingData': trainingData.map((data) => data.serialize()).toList(),
      'coefficient': coefficient,
      'nSuggestions': nSuggestions,
      'nMutations': nMutations,
      'nSubstitutions': nSubstitutions,
      'generateCandidates': generateCandidates,
    };
  }

  static ActiveLearningEngineeringIterationConfig deserialize(Map<String, dynamic> jsonMap) {
    return ActiveLearningEngineeringIterationConfig((b) => b
      ..iteration = jsonMap['iteration'] as int
      ..baseSequences = jsonMap['baseSequences'] != null
          ? ListBuilder<String>(List<String>.from(jsonMap['baseSequences'] as List))
          : null
      ..trainingData = ListBuilder<SequenceData>(
          (jsonMap['trainingData'] as List).map((e) => SequenceDataSerial.deserialize(e as Map<String, dynamic>)))
      ..coefficient = jsonMap['coefficient'] as num
      ..nSuggestions = jsonMap['nSuggestions'] as int
      ..nMutations = jsonMap['nMutations'] as int?
      ..nSubstitutions = jsonMap['nSubstitutions'] as int?
      ..generateCandidates = jsonMap['generateCandidates'] as bool?);
  }
}

extension ALResultSerial on ActiveLearningResult {
  Map<String, dynamic> serialize() {
    return {
      'entity_id': entityId,
      'prediction': prediction,
      'uncertainty': uncertainty,
      'score': score,
    };
  }

  static ActiveLearningResult deserialize(Map<String, dynamic> jsonMap) {
    return ActiveLearningResult(
      (b) => b
        ..entityId = jsonMap['entity_id'] as String
        ..prediction = jsonMap['prediction'] as String
        ..uncertainty = jsonMap['uncertainty'] as num
        ..score = jsonMap['score'] as num,
    );
  }
}

extension ALIterationResultSerial on ActiveLearningIterationResult {
  Map<String, dynamic> serialize() {
    return {
      'iteration': iteration,
      'results': results.map((result) => result.serialize()).toList(),
      'suggestions': suggestions.toList(),
    };
  }

  static ActiveLearningIterationResult deserialize(Map<String, dynamic> jsonMap) {
    return ActiveLearningIterationResult((b) => b
      ..iteration = jsonMap['iteration'] as int
      ..results = ListBuilder<ActiveLearningResult>(
          (jsonMap['results'] as List).map((e) => ALResultSerial.deserialize(e as Map<String, dynamic>)))
      ..suggestions = ListBuilder<String>(List<String>.from(jsonMap['suggestions'] as List)));
  }
}
