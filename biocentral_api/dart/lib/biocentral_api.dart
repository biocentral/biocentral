// Convenience exports for custom clients built atop the generated API

export 'src/clients/tasks/biocentral_server_task.dart' show BiocentralServerTask, BiocentralTaskFailure;
export 'src/high_level_api.dart'
    show BiocentralAPI, BiocentralAPIHealth, CustomModelsAPI, EmbeddingAPI, PredictAPI, ProteinsAPI, ActiveLearningAPI;
export 'src/model/model_metadata.dart' show ModelMetadata;
export 'src/model/bootstrapped_metric.dart' show BootstrappedMetric;
export 'src/model/cluster_hbi_response.dart' show ClusterHBIResponse;
export 'src/model/split_hbi_response.dart' show SplitHBIResponse;
export 'src/extensions/serialization_extensions.dart';
export 'src/extensions/bootstrapped_metric_ext.dart';
export 'src/extensions/string_extensions.dart';
export 'src/extensions/enum_wire_name_extensions.dart';
export 'src/extensions/biotrainer_model_result_ext.dart';
export 'src/model/training_result.dart' show TrainingResult;
export 'src/model/test_result.dart' show TestResult;
export 'src/model/biotrainer_model_result.dart' show BiotrainerModelResult; // TODO: .config()
export 'src/model/biotrainer_inference_result.dart' show BiotrainerInferenceResult;
export 'src/model/biotrainer_model_update.dart' show BiotrainerModelUpdate;
export 'src/model/projection_result.dart' show ProjectionResult;
export 'src/model/perplexity_result.dart' show PerplexityResult;
export 'src/model/zero_shot_method.dart' show ZeroShotMethod;
export 'src/model/prediction.dart' show Prediction;
export 'src/model/protocol.dart' show Protocol;
export 'src/model/sequence_data.dart' show SequenceData;
export 'src/model/task_dto.dart' show TaskDTO;
export 'src/model/task_status.dart' show TaskStatus;
export 'src/model/taxonomy_item.dart' show TaxonomyItem;
export 'src/model/biocentral_service_stats.dart' show BiocentralServiceStats;
export 'src/model/research_stats.dart' show ResearchStats;
export 'src/model/common_embedder.dart' show CommonEmbedder;
export 'src/model/biocentral_model_result.dart' show BiocentralModelResult;
export 'src/model/biotrainer_checkpoint.dart' show BiotrainerCheckpoint;
export 'src/model/active_learning_screening_campaign_config.dart' show ActiveLearningScreeningCampaignConfig;
export 'src/model/active_learning_screening_iteration_config.dart' show ActiveLearningScreeningIterationConfig;
export 'src/model/active_learning_engineering_campaign_config.dart' show ActiveLearningEngineeringCampaignConfig;
export 'src/model/mutation.dart' show Mutation;
export 'src/model/substitution_exclusions.dart' show SubstitutionExclusions;
export 'src/model/active_learning_engineering_iteration_config.dart' show ActiveLearningEngineeringIterationConfig;
export 'src/model/active_learning_model_type.dart' show ActiveLearningModelType;
export 'src/model/active_learning_optimization_mode.dart' show ActiveLearningOptimizationMode;
export 'src/model/active_learning_iteration_result.dart' show ActiveLearningIterationResult;
export 'src/model/active_learning_result.dart' show ActiveLearningResult;
