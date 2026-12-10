# biocentral_api.model.ActiveLearningEvaluationResult

## Load the model package
```dart
import 'package:biocentral_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**target** | **String** | Set of variants the metrics were computed on. candidates: the round's candidates; picked: the candidates the round chose, both with the predictions the round ranked them by, in every simulation that predicts values. train: the variants the model was trained on; validation: its validation split; landscape: the landscape variants it has not seen, all predicted by the round's trained model, in engineering simulations with a model | 
**iteration** | **int** | Round (one-indexed) of the model that was evaluated | 
**nEvaluated** | **int** | Number of variants evaluated | 
**metrics** | [**BuiltList&lt;BootstrappedMetric&gt;**](BootstrappedMetric.md) | Metrics defined for the size of the evaluated set | 
**omitted** | **BuiltList&lt;String&gt;** | Metrics that were asked for but are not in metrics: NDCG@k needs at least k variants (a percentage cut-off at least one variant in the cut-off), Spearman at least 3, rankings need labels and predictions that vary, and results that are not finite are dropped | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


