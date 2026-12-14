// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers = (Serializers().toBuilder()
      ..add(ActiveLearningEngineeringCampaignConfig.serializer)
      ..add(ActiveLearningEngineeringIterationConfig.serializer)
      ..add(ActiveLearningEngineeringIterationRequest.serializer)
      ..add(ActiveLearningEngineeringSimulationConfig.serializer)
      ..add(ActiveLearningEngineeringSimulationRequest.serializer)
      ..add(ActiveLearningEvaluationResult.serializer)
      ..add(ActiveLearningEvaluationResultTargetEnum.serializer)
      ..add(ActiveLearningIterationResult.serializer)
      ..add(ActiveLearningModelType.serializer)
      ..add(ActiveLearningOptimizationMode.serializer)
      ..add(ActiveLearningResult.serializer)
      ..add(ActiveLearningScreeningCampaignConfig.serializer)
      ..add(ActiveLearningScreeningIterationConfig.serializer)
      ..add(ActiveLearningScreeningIterationRequest.serializer)
      ..add(ActiveLearningScreeningSimulationConfig.serializer)
      ..add(ActiveLearningScreeningSimulationRequest.serializer)
      ..add(ActiveLearningScreeningSimulationResult.serializer)
      ..add(ActiveLearningStoppingConfig.serializer)
      ..add(BiocentralModelResult.serializer)
      ..add(BiocentralPredictionModel.serializer)
      ..add(BiocentralServerCustomModelsEndpointModelsErrorResponse.serializer)
      ..add(
          BiocentralServerServerManagementSharedEndpointModelsErrorModelsErrorResponse
              .serializer)
      ..add(BiocentralServiceStats.serializer)
      ..add(BiotrainerCheckpoint.serializer)
      ..add(BiotrainerInferenceResult.serializer)
      ..add(BiotrainerModelResult.serializer)
      ..add(BiotrainerModelUpdate.serializer)
      ..add(BiotrainerPrediction.serializer)
      ..add(BootstrappedMetric.serializer)
      ..add(ClusterHBIRequest.serializer)
      ..add(ClusterHBIResponse.serializer)
      ..add(ClusteringRequest.serializer)
      ..add(CommonEmbedder.serializer)
      ..add(ConfigOptionsResponse.serializer)
      ..add(ConfigVerificationRequest.serializer)
      ..add(ConfigVerificationResponse.serializer)
      ..add(DerivedValues.serializer)
      ..add(DrawFromPool.serializer)
      ..add(DrawFromPoolMethodEnum.serializer)
      ..add(EmbedRequest.serializer)
      ..add(EmbeddingProgress.serializer)
      ..add(EmbeddingStats.serializer)
      ..add(EpochMetrics.serializer)
      ..add(FixedDepth.serializer)
      ..add(FixedDepthMethodEnum.serializer)
      ..add(GetMissingEmbeddingsRequest.serializer)
      ..add(GetMissingEmbeddingsResponse.serializer)
      ..add(GetProjectionConfigResponse.serializer)
      ..add(HTTPValidationError.serializer)
      ..add(LocationInner.serializer)
      ..add(McdLowerBound.serializer)
      ..add(McdMean.serializer)
      ..add(McdStd.serializer)
      ..add(McdUpperBound.serializer)
      ..add(ModelMetadata.serializer)
      ..add(ModelMetadataResponse.serializer)
      ..add(ModelOutput.serializer)
      ..add(MutateBaseSequences.serializer)
      ..add(MutateBaseSequencesMethodEnum.serializer)
      ..add(MutateBestMeasured.serializer)
      ..add(MutateBestMeasuredMethodEnum.serializer)
      ..add(Mutation.serializer)
      ..add(MutationGenerationStrategy.serializer)
      ..add(NotFoundErrorResponse.serializer)
      ..add(OutputClass.serializer)
      ..add(OutputType.serializer)
      ..add(PerplexityRequest.serializer)
      ..add(PerplexityResult.serializer)
      ..add(PoissonDepth.serializer)
      ..add(PoissonDepthMethodEnum.serializer)
      ..add(Prediction.serializer)
      ..add(Prediction1.serializer)
      ..add(PredictionRequest.serializer)
      ..add(ProjectionRequest.serializer)
      ..add(ProjectionResult.serializer)
      ..add(ProjectionsData.serializer)
      ..add(ProjectionsMetadata.serializer)
      ..add(ProteinAnnotations.serializer)
      ..add(Protocol.serializer)
      ..add(RawPrediction.serializer)
      ..add(ResearchStats.serializer)
      ..add(ResearchStatsResponse.serializer)
      ..add(ScheduledStrategy.serializer)
      ..add(SequenceData.serializer)
      ..add(ServiceStatsResponse.serializer)
      ..add(SplitHBIRequest.serializer)
      ..add(SplitHBIResponse.serializer)
      ..add(StartInferenceRequest.serializer)
      ..add(StartTaskResponse.serializer)
      ..add(StartTrainingRequest.serializer)
      ..add(Strategy.serializer)
      ..add(SubstitutionDepth.serializer)
      ..add(TaskDTO.serializer)
      ..add(TaskStatus.serializer)
      ..add(TaskStatusResponse.serializer)
      ..add(TaxonomyItem.serializer)
      ..add(TaxonomyRequest.serializer)
      ..add(TaxonomyResponse.serializer)
      ..add(TestResult.serializer)
      ..add(TrainingResult.serializer)
      ..add(UniformDepth.serializer)
      ..add(UniformDepthMethodEnum.serializer)
      ..add(ValidationError.serializer)
      ..add(ZeroShotMethod.serializer)
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(ActiveLearningResult)]),
          () => ListBuilder<ActiveLearningResult>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(BiocentralPredictionModel)]),
          () => ListBuilder<BiocentralPredictionModel>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(BiotrainerCheckpoint)]),
          () => ListBuilder<BiotrainerCheckpoint>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(BiotrainerCheckpoint)]),
          () => ListBuilder<BiotrainerCheckpoint>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(BiotrainerPrediction)]),
          () => ListBuilder<BiotrainerPrediction>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(num)]),
          () => MapBuilder<String, num>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BootstrappedMetric)]),
          () => ListBuilder<BootstrappedMetric>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BootstrappedMetric)]),
          () => ListBuilder<BootstrappedMetric>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BootstrappedMetric)]),
          () => ListBuilder<BootstrappedMetric>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType(
                BuiltList, const [const FullType(BootstrappedMetric)])
          ]),
          () => MapBuilder<String, BuiltList<BootstrappedMetric>>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BootstrappedMetric)]),
          () => ListBuilder<BootstrappedMetric>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType(BuiltList, const [const FullType(String)])
          ]),
          () => MapBuilder<String, BuiltList<String>>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(LocationInner)]),
          () => ListBuilder<LocationInner>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ModelMetadata)]),
          () => ListBuilder<ModelMetadata>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ModelOutput)]),
          () => ListBuilder<ModelOutput>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Mutation)]),
          () => ListBuilder<Mutation>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(OutputClass)]),
          () => ListBuilder<OutputClass>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType.nullable(JsonObject)]),
          () => ListBuilder<JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(SequenceData)]),
          () => ListBuilder<SequenceData>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(SequenceData)]),
          () => ListBuilder<SequenceData>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(SequenceData)]),
          () => ListBuilder<SequenceData>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ScheduledStrategy)]),
          () => ListBuilder<ScheduledStrategy>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BootstrappedMetric)]),
          () => ListBuilder<BootstrappedMetric>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BootstrappedMetric)]),
          () => ListBuilder<BootstrappedMetric>())
      ..addBuilderFactory(
          const FullType(BuiltList,
              const [const FullType(ActiveLearningEvaluationResult)]),
          () => ListBuilder<ActiveLearningEvaluationResult>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [
            const FullType(BuiltList, const [const FullType(String)])
          ]),
          () => ListBuilder<BuiltList<String>>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(int)]),
          () => ListBuilder<int>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(ActiveLearningIterationResult)]),
          () => ListBuilder<ActiveLearningIterationResult>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(SequenceData)]),
          () => ListBuilder<SequenceData>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(num)]),
          () => ListBuilder<num>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(num)]),
          () => ListBuilder<num>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType.nullable(num)]),
          () => ListBuilder<num?>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(num)]),
          () => ListBuilder<num>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(num)]),
          () => ListBuilder<num>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(int)]),
          () => ListBuilder<int>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TaskDTO)]),
          () => ListBuilder<TaskDTO>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TaxonomyItem)]),
          () => ListBuilder<TaxonomyItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ValidationError)]),
          () => ListBuilder<ValidationError>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(int)]),
          () => ListBuilder<int>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType.nullable(JsonObject)]),
          () => ListBuilder<JsonObject?>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType.nullable(JsonObject)]),
          () => ListBuilder<JsonObject?>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType.nullable(JsonObject)]),
          () => ListBuilder<JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType(BuiltList, const [const FullType(Prediction)])
          ]),
          () => MapBuilder<String, BuiltList<Prediction>>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(SequenceData)]),
          () => ListBuilder<SequenceData>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType(BuiltList, const [const FullType(String)])
          ]),
          () => MapBuilder<String, BuiltList<String>>())
      ..addBuilderFactory(
          const FullType(BuiltSet, const [const FullType(String)]),
          () => SetBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType(
                BuiltList, const [const FullType.nullable(JsonObject)])
          ]),
          () => MapBuilder<String, BuiltList<JsonObject?>>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(int)]),
          () => MapBuilder<String, int>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(num)]),
          () => MapBuilder<String, num>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(int)]),
          () => MapBuilder<String, int>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(num)]),
          () => MapBuilder<String, num>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(num)]),
          () => MapBuilder<String, num>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(num)]),
          () => MapBuilder<String, num>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(SequenceData)]),
          () => ListBuilder<SequenceData>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType.nullable(JsonObject)]),
          () => ListBuilder<JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap,
              const [const FullType(String), const FullType(TrainingResult)]),
          () => MapBuilder<String, TrainingResult>())
      ..addBuilderFactory(
          const FullType(BuiltMap,
              const [const FullType(String), const FullType(TestResult)]),
          () => MapBuilder<String, TestResult>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(BiotrainerPrediction)]),
          () => ListBuilder<BiotrainerPrediction>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>()))
    .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
