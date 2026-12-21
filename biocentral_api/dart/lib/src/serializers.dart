//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:biocentral_api/src/date_serializer.dart';
import 'package:biocentral_api/src/model/date.dart';

import 'package:biocentral_api/src/model/active_learning_engineering_campaign_config.dart';
import 'package:biocentral_api/src/model/active_learning_engineering_iteration_config.dart';
import 'package:biocentral_api/src/model/active_learning_engineering_iteration_request.dart';
import 'package:biocentral_api/src/model/active_learning_engineering_simulation_config.dart';
import 'package:biocentral_api/src/model/active_learning_engineering_simulation_request.dart';
import 'package:biocentral_api/src/model/active_learning_evaluation_result.dart';
import 'package:biocentral_api/src/model/active_learning_iteration_result.dart';
import 'package:biocentral_api/src/model/active_learning_model_type.dart';
import 'package:biocentral_api/src/model/active_learning_optimization_mode.dart';
import 'package:biocentral_api/src/model/active_learning_result.dart';
import 'package:biocentral_api/src/model/active_learning_screening_campaign_config.dart';
import 'package:biocentral_api/src/model/active_learning_screening_iteration_config.dart';
import 'package:biocentral_api/src/model/active_learning_screening_iteration_request.dart';
import 'package:biocentral_api/src/model/active_learning_screening_simulation_config.dart';
import 'package:biocentral_api/src/model/active_learning_screening_simulation_request.dart';
import 'package:biocentral_api/src/model/active_learning_screening_simulation_result.dart';
import 'package:biocentral_api/src/model/active_learning_stopping_config.dart';
import 'package:biocentral_api/src/model/annotated_variant.dart';
import 'package:biocentral_api/src/model/binding_result.dart';
import 'package:biocentral_api/src/model/biocentral_model_result.dart';
import 'package:biocentral_api/src/model/biocentral_prediction_model.dart';
import 'package:biocentral_api/src/model/biocentral_server_custom_models_endpoint_models_error_response.dart';
import 'package:biocentral_api/src/model/biocentral_server_server_management_shared_endpoint_models_error_models_error_response.dart';
import 'package:biocentral_api/src/model/biocentral_service_stats.dart';
import 'package:biocentral_api/src/model/biotrainer_checkpoint.dart';
import 'package:biocentral_api/src/model/biotrainer_inference_result.dart';
import 'package:biocentral_api/src/model/biotrainer_model_result.dart';
import 'package:biocentral_api/src/model/biotrainer_model_update.dart';
import 'package:biocentral_api/src/model/biotrainer_prediction.dart';
import 'package:biocentral_api/src/model/bootstrapped_metric.dart';
import 'package:biocentral_api/src/model/cluster_hbi_request.dart';
import 'package:biocentral_api/src/model/cluster_hbi_response.dart';
import 'package:biocentral_api/src/model/clustering_request.dart';
import 'package:biocentral_api/src/model/common_embedder.dart';
import 'package:biocentral_api/src/model/config_options_response.dart';
import 'package:biocentral_api/src/model/config_verification_request.dart';
import 'package:biocentral_api/src/model/config_verification_response.dart';
import 'package:biocentral_api/src/model/derived_values.dart';
import 'package:biocentral_api/src/model/embed_request.dart';
import 'package:biocentral_api/src/model/embedding_progress.dart';
import 'package:biocentral_api/src/model/embedding_stats.dart';
import 'package:biocentral_api/src/model/epoch_metrics.dart';
import 'package:biocentral_api/src/model/extinction_coefficient.dart';
import 'package:biocentral_api/src/model/get_missing_embeddings_request.dart';
import 'package:biocentral_api/src/model/get_missing_embeddings_response.dart';
import 'package:biocentral_api/src/model/get_projection_config_response.dart';
import 'package:biocentral_api/src/model/http_validation_error.dart';
import 'package:biocentral_api/src/model/half_life.dart';
import 'package:biocentral_api/src/model/location_inner.dart';
import 'package:biocentral_api/src/model/mcd_lower_bound.dart';
import 'package:biocentral_api/src/model/mcd_mean.dart';
import 'package:biocentral_api/src/model/mcd_std.dart';
import 'package:biocentral_api/src/model/mcd_upper_bound.dart';
import 'package:biocentral_api/src/model/model_metadata.dart';
import 'package:biocentral_api/src/model/model_metadata_response.dart';
import 'package:biocentral_api/src/model/model_output_meta_data.dart';
import 'package:biocentral_api/src/model/mutation.dart';
import 'package:biocentral_api/src/model/mutation_output.dart';
import 'package:biocentral_api/src/model/mutation_score.dart';
import 'package:biocentral_api/src/model/not_found_error_response.dart';
import 'package:biocentral_api/src/model/output_class.dart';
import 'package:biocentral_api/src/model/output_type.dart';
import 'package:biocentral_api/src/model/per_residue_class_output.dart';
import 'package:biocentral_api/src/model/per_residue_value_output.dart';
import 'package:biocentral_api/src/model/per_sequence_class_output.dart';
import 'package:biocentral_api/src/model/per_sequence_value_output.dart';
import 'package:biocentral_api/src/model/perplexity_request.dart';
import 'package:biocentral_api/src/model/perplexity_result.dart';
import 'package:biocentral_api/src/model/prediction.dart';
import 'package:biocentral_api/src/model/prediction_request.dart';
import 'package:biocentral_api/src/model/projection_request.dart';
import 'package:biocentral_api/src/model/projection_result.dart';
import 'package:biocentral_api/src/model/projections_data.dart';
import 'package:biocentral_api/src/model/projections_metadata.dart';
import 'package:biocentral_api/src/model/prot_param_result.dart';
import 'package:biocentral_api/src/model/protein_analysis_request.dart';
import 'package:biocentral_api/src/model/protein_analysis_result.dart';
import 'package:biocentral_api/src/model/protein_annotations.dart';
import 'package:biocentral_api/src/model/protocol.dart';
import 'package:biocentral_api/src/model/raw_prediction.dart';
import 'package:biocentral_api/src/model/research_stats.dart';
import 'package:biocentral_api/src/model/research_stats_response.dart';
import 'package:biocentral_api/src/model/residue_composition.dart';
import 'package:biocentral_api/src/model/secondary_structure_result.dart';
import 'package:biocentral_api/src/model/sequence_data.dart';
import 'package:biocentral_api/src/model/service_stats_response.dart';
import 'package:biocentral_api/src/model/split_hbi_request.dart';
import 'package:biocentral_api/src/model/split_hbi_response.dart';
import 'package:biocentral_api/src/model/start_inference_request.dart';
import 'package:biocentral_api/src/model/start_task_response.dart';
import 'package:biocentral_api/src/model/start_training_request.dart';
import 'package:biocentral_api/src/model/task_dto.dart';
import 'package:biocentral_api/src/model/task_dto_predictions_value_inner.dart';
import 'package:biocentral_api/src/model/task_status.dart';
import 'package:biocentral_api/src/model/task_status_response.dart';
import 'package:biocentral_api/src/model/taxonomy_item.dart';
import 'package:biocentral_api/src/model/taxonomy_request.dart';
import 'package:biocentral_api/src/model/taxonomy_response.dart';
import 'package:biocentral_api/src/model/test_result.dart';
import 'package:biocentral_api/src/model/training_result.dart';
import 'package:biocentral_api/src/model/uni_prot_comment.dart';
import 'package:biocentral_api/src/model/uni_prot_cross_reference.dart';
import 'package:biocentral_api/src/model/uni_prot_entry.dart';
import 'package:biocentral_api/src/model/uni_prot_feature.dart';
import 'package:biocentral_api/src/model/uni_prot_match_type.dart';
import 'package:biocentral_api/src/model/uni_prot_result.dart';
import 'package:biocentral_api/src/model/validation_error.dart';
import 'package:biocentral_api/src/model/variant.dart';
import 'package:biocentral_api/src/model/variant_effect.dart';
import 'package:biocentral_api/src/model/variant_effect_annotation.dart';
import 'package:biocentral_api/src/model/variant_source.dart';
import 'package:biocentral_api/src/model/variant_source_annotation.dart';
import 'package:biocentral_api/src/model/zero_shot_method.dart';

part 'serializers.g.dart';

@SerializersFor([
  ActiveLearningEngineeringCampaignConfig,
  ActiveLearningEngineeringIterationConfig,
  ActiveLearningEngineeringIterationRequest,
  ActiveLearningEngineeringSimulationConfig,
  ActiveLearningEngineeringSimulationRequest,
  ActiveLearningEvaluationResult,
  ActiveLearningIterationResult,
  ActiveLearningModelType,
  ActiveLearningOptimizationMode,
  ActiveLearningResult,
  ActiveLearningScreeningCampaignConfig,
  ActiveLearningScreeningIterationConfig,
  ActiveLearningScreeningIterationRequest,
  ActiveLearningScreeningSimulationConfig,
  ActiveLearningScreeningSimulationRequest,
  ActiveLearningScreeningSimulationResult,
  ActiveLearningStoppingConfig,
  AnnotatedVariant,
  BindingResult,
  BiocentralModelResult,
  BiocentralPredictionModel,
  BiocentralServerCustomModelsEndpointModelsErrorResponse,
  BiocentralServerServerManagementSharedEndpointModelsErrorModelsErrorResponse,
  BiocentralServiceStats,
  BiotrainerCheckpoint,
  BiotrainerInferenceResult,
  BiotrainerModelResult,
  BiotrainerModelUpdate,
  BiotrainerPrediction,
  BootstrappedMetric,
  ClusterHBIRequest,
  ClusterHBIResponse,
  ClusteringRequest,
  CommonEmbedder,
  ConfigOptionsResponse,
  ConfigVerificationRequest,
  ConfigVerificationResponse,
  DerivedValues,
  EmbedRequest,
  EmbeddingProgress,
  EmbeddingStats,
  EpochMetrics,
  ExtinctionCoefficient,
  GetMissingEmbeddingsRequest,
  GetMissingEmbeddingsResponse,
  GetProjectionConfigResponse,
  HTTPValidationError,
  HalfLife,
  LocationInner,
  McdLowerBound,
  McdMean,
  McdStd,
  McdUpperBound,
  ModelMetadata,
  ModelMetadataResponse,
  ModelOutputMetaData,
  Mutation,
  MutationOutput,
  MutationScore,
  NotFoundErrorResponse,
  OutputClass,
  OutputType,
  PerResidueClassOutput,
  PerResidueValueOutput,
  PerSequenceClassOutput,
  PerSequenceValueOutput,
  PerplexityRequest,
  PerplexityResult,
  Prediction,
  PredictionRequest,
  ProjectionRequest,
  ProjectionResult,
  ProjectionsData,
  ProjectionsMetadata,
  ProtParamResult,
  ProteinAnalysisRequest,
  ProteinAnalysisResult,
  ProteinAnnotations,
  Protocol,
  RawPrediction,
  ResearchStats,
  ResearchStatsResponse,
  ResidueComposition,
  SecondaryStructureResult,
  SequenceData,
  ServiceStatsResponse,
  SplitHBIRequest,
  SplitHBIResponse,
  StartInferenceRequest,
  StartTaskResponse,
  StartTrainingRequest,
  TaskDTO,
  TaskDTOPredictionsValueInner,
  TaskStatus,
  TaskStatusResponse,
  TaxonomyItem,
  TaxonomyRequest,
  TaxonomyResponse,
  TestResult,
  TrainingResult,
  UniProtComment,
  UniProtCrossReference,
  UniProtEntry,
  UniProtFeature,
  UniProtMatchType,
  UniProtResult,
  ValidationError,
  Variant,
  VariantEffect,
  VariantEffectAnnotation,
  VariantSource,
  VariantSourceAnnotation,
  ZeroShotMethod,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(String)]),
        () => MapBuilder<String, String>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(ResidueComposition)]),
        () => MapBuilder<String, ResidueComposition>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(OutputClass)]),
        () => ListBuilder<OutputClass>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(TaskDTO)]),
        () => ListBuilder<TaskDTO>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ActiveLearningResult)]),
        () => ListBuilder<ActiveLearningResult>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(num)]),
        () => MapBuilder<String, num>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Mutation)]),
        () => ListBuilder<Mutation>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(BuiltList, [FullType(String)])]),
        () => ListBuilder<BuiltList<String>>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ModelOutputMetaData)]),
        () => ListBuilder<ModelOutputMetaData>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(MutationScore)]),
        () => ListBuilder<MutationScore>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CommonEmbedder)]),
        () => ListBuilder<CommonEmbedder>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(TrainingResult)]),
        () => MapBuilder<String, TrainingResult>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ModelMetadata)]),
        () => ListBuilder<ModelMetadata>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(TaxonomyItem)]),
        () => ListBuilder<TaxonomyItem>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ActiveLearningIterationResult)]),
        () => ListBuilder<ActiveLearningIterationResult>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(LocationInner)]),
        () => ListBuilder<LocationInner>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(BootstrappedMetric)]),
        () => ListBuilder<BootstrappedMetric>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(int)]),
        () => MapBuilder<String, int>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType.nullable(num)]),
        () => ListBuilder<num>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(TestResult)]),
        () => MapBuilder<String, TestResult>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(BiocentralPredictionModel)]),
        () => ListBuilder<BiocentralPredictionModel>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(SequenceData)]),
        () => ListBuilder<SequenceData>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(num)]),
        () => ListBuilder<num>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltSet, [FullType(String)]),
        () => SetBuilder<String>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(BootstrappedMetric)])]),
        () => MapBuilder<String, BuiltList<BootstrappedMetric>>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AnnotatedVariant)]),
        () => ListBuilder<AnnotatedVariant>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(TaskDTOPredictionsValueInner)])]),
        () => MapBuilder<String, BuiltList<TaskDTOPredictionsValueInner>>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(TaskDTOPredictionsValueInner)]),
        () => ListBuilder<TaskDTOPredictionsValueInner>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(UniProtComment)]),
        () => ListBuilder<UniProtComment>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType.nullable(JsonObject)]),
        () => ListBuilder<JsonObject>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(String)])]),
        () => MapBuilder<String, BuiltList<String>>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(BiotrainerPrediction)]),
        () => ListBuilder<BiotrainerPrediction>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ActiveLearningEvaluationResult)]),
        () => ListBuilder<ActiveLearningEvaluationResult>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(int)]),
        () => ListBuilder<int>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(UniProtCrossReference)]),
        () => ListBuilder<UniProtCrossReference>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(BiotrainerCheckpoint)]),
        () => ListBuilder<BiotrainerCheckpoint>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ProteinAnalysisResult)]),
        () => ListBuilder<ProteinAnalysisResult>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
        () => MapBuilder<String, JsonObject?>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(JsonObject)])]),
        () => MapBuilder<String, BuiltList<JsonObject>>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ValidationError)]),
        () => ListBuilder<ValidationError>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(String)]),
        () => ListBuilder<String>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(UniProtFeature)]),
        () => ListBuilder<UniProtFeature>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(UniProtEntry)]),
        () => ListBuilder<UniProtEntry>(),
      )
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
