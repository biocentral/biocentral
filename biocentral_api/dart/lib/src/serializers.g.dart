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
      ..add(AnnotatedVariant.serializer)
      ..add(BindingResult.serializer)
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
      ..add(EmbedRequest.serializer)
      ..add(EmbeddingProgress.serializer)
      ..add(EmbeddingStats.serializer)
      ..add(EpochMetrics.serializer)
      ..add(ExtinctionCoefficient.serializer)
      ..add(GetMissingEmbeddingsRequest.serializer)
      ..add(GetMissingEmbeddingsResponse.serializer)
      ..add(GetProjectionConfigResponse.serializer)
      ..add(HTTPValidationError.serializer)
      ..add(HalfLife.serializer)
      ..add(LocationInner.serializer)
      ..add(McdLowerBound.serializer)
      ..add(McdMean.serializer)
      ..add(McdStd.serializer)
      ..add(McdUpperBound.serializer)
      ..add(ModelMetadata.serializer)
      ..add(ModelMetadataResponse.serializer)
      ..add(ModelOutputMetaData.serializer)
      ..add(Mutation.serializer)
      ..add(MutationOutput.serializer)
      ..add(MutationOutputKindEnum.serializer)
      ..add(MutationScore.serializer)
      ..add(NotFoundErrorResponse.serializer)
      ..add(OutputClass.serializer)
      ..add(OutputType.serializer)
      ..add(PerResidueClassOutput.serializer)
      ..add(PerResidueClassOutputKindEnum.serializer)
      ..add(PerResidueValueOutput.serializer)
      ..add(PerResidueValueOutputKindEnum.serializer)
      ..add(PerSequenceClassOutput.serializer)
      ..add(PerSequenceClassOutputKindEnum.serializer)
      ..add(PerSequenceValueOutput.serializer)
      ..add(PerSequenceValueOutputKindEnum.serializer)
      ..add(PerplexityRequest.serializer)
      ..add(PerplexityResult.serializer)
      ..add(Prediction.serializer)
      ..add(PredictionRequest.serializer)
      ..add(ProjectionRequest.serializer)
      ..add(ProjectionResult.serializer)
      ..add(ProjectionsData.serializer)
      ..add(ProjectionsMetadata.serializer)
      ..add(ProtParamResult.serializer)
      ..add(ProteinAnalysisRequest.serializer)
      ..add(ProteinAnalysisResult.serializer)
      ..add(ProteinAnnotations.serializer)
      ..add(Protocol.serializer)
      ..add(RawPrediction.serializer)
      ..add(ResearchStats.serializer)
      ..add(ResearchStatsResponse.serializer)
      ..add(ResidueComposition.serializer)
      ..add(SecondaryStructureResult.serializer)
      ..add(SequenceData.serializer)
      ..add(ServiceStatsResponse.serializer)
      ..add(SplitHBIRequest.serializer)
      ..add(SplitHBIResponse.serializer)
      ..add(StartInferenceRequest.serializer)
      ..add(StartTaskResponse.serializer)
      ..add(StartTrainingRequest.serializer)
      ..add(TaskDTO.serializer)
      ..add(TaskDTOPredictionsValueInner.serializer)
      ..add(TaskStatus.serializer)
      ..add(TaskStatusResponse.serializer)
      ..add(TaxonomyItem.serializer)
      ..add(TaxonomyRequest.serializer)
      ..add(TaxonomyResponse.serializer)
      ..add(TestResult.serializer)
      ..add(TrainingResult.serializer)
      ..add(UniProtComment.serializer)
      ..add(UniProtCrossReference.serializer)
      ..add(UniProtEntry.serializer)
      ..add(UniProtFeature.serializer)
      ..add(UniProtMatchType.serializer)
      ..add(UniProtResult.serializer)
      ..add(ValidationError.serializer)
      ..add(Variant.serializer)
      ..add(VariantEffect.serializer)
      ..add(VariantEffectAnnotation.serializer)
      ..add(VariantSource.serializer)
      ..add(VariantSourceAnnotation.serializer)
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
          const FullType(
              BuiltList, const [const FullType(ModelOutputMetaData)]),
          () => ListBuilder<ModelOutputMetaData>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Mutation)]),
          () => ListBuilder<Mutation>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Mutation)]),
          () => ListBuilder<Mutation>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(MutationScore)]),
          () => ListBuilder<MutationScore>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(OutputClass)]),
          () => ListBuilder<OutputClass>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType.nullable(JsonObject)]),
          () => ListBuilder<JsonObject?>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(ProteinAnalysisResult)]),
          () => ListBuilder<ProteinAnalysisResult>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType(
                BuiltList, const [const FullType(TaskDTOPredictionsValueInner)])
          ]),
          () => MapBuilder<String, BuiltList<TaskDTOPredictionsValueInner>>())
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
          const FullType(BuiltList, const [const FullType(UniProtFeature)]),
          () => ListBuilder<UniProtFeature>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AnnotatedVariant)]),
          () => ListBuilder<AnnotatedVariant>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(UniProtComment)]),
          () => ListBuilder<UniProtComment>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(UniProtCrossReference)]),
          () => ListBuilder<UniProtCrossReference>())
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
          const FullType(BuiltList, const [const FullType(UniProtEntry)]),
          () => ListBuilder<UniProtEntry>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ValidationError)]),
          () => ListBuilder<ValidationError>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(int)]),
          () => ListBuilder<int>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(num)]),
          () => ListBuilder<num>())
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
            const FullType(
                BuiltList, const [const FullType.nullable(JsonObject)])
          ]),
          () => MapBuilder<String, BuiltList<JsonObject?>>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType(ResidueComposition)
          ]),
          () => MapBuilder<String, ResidueComposition>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(int)]),
          () => MapBuilder<String, int>())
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
