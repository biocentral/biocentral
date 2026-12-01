# biocentral_api.model.ActiveLearningEngineeringSimulationConfig

## Load the model package
```dart
import 'package:biocentral_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**simulationData** | [**BuiltList&lt;SequenceData&gt;**](SequenceData.md) | List of all sequence data for the simulation | 
**nStart** | **int** | Number of initial sequences to use for training (chosen randomly, seed from campaign config used) | [optional] 
**startIds** | **BuiltList&lt;String&gt;** | List of sequence IDs to start the simulated campaign | [optional] 
**nSuggestionsPerIteration** | **int** | Number of suggestions to propose per iteration | 
**stoppingConfig** | [**ActiveLearningStoppingConfig**](ActiveLearningStoppingConfig.md) | Stopping criteria for the simulation | 
**hitPercentile** | **num** | Percentile of all labels that counts as a hit (modes: MAXIMIZE, MINIMIZE). 1.0 means the top/bottom 1% of the labels. | [optional] [default to 1.0]
**nCandidatesPerIteration** | **int** | Number of unlabelled landscape variants to score per iteration | [optional] [default to 1000]
**generateCandidates** | **bool** | Build each round's candidates by mutating the variants measured so far, keeping only those the landscape contains, instead of drawing them from the landscape uniformly | [optional] [default to false]
**nSubstitutions** | **int** | Substitutions each generated candidate carries against its base sequence (generate_candidates only) | [optional] [default to 1]
**validationEvaluation** | [**ActiveLearningEvaluationSchedule**](ActiveLearningEvaluationSchedule.md) | Evaluate round models on their validation split. Ignored for the RANDOM model | [optional] [default to ActiveLearningEvaluationSchedule.NONE]
**landscapeEvaluation** | [**ActiveLearningEvaluationSchedule**](ActiveLearningEvaluationSchedule.md) | Evaluate round models on all landscape variants they have not seen. Every round holds the embeddings of the whole landscape in memory for the whole simulation. Ignored for the RANDOM model | [optional] [default to ActiveLearningEvaluationSchedule.NONE]
**keepFinalModel** | **bool** | Return the last round's model with the result, as its final_model. Ignored for the RANDOM model | [optional] [default to false]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


