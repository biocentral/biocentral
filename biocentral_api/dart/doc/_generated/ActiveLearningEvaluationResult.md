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
**metrics** | [**BuiltList&lt;BootstrappedMetric&gt;**](BootstrappedMetric.md) | Metrics defined for the size of the evaluated set: mae, rmse, spearman and ndcg_k, and for the landscape precision_top_k (share of the k variants predicted best that are among the k best) and bias_top_k and mae_top_k (error on the k best). k is a number of variants or a percentage of the set, e.g. 10 or 10pct. The landscape also has mae_<to>_<group> and bias_<to>_<group>, the error on the variants within a range of mutational distances to the closest variant the model has seen (to is nearest_seen) or to the wildtype (to is wildtype), e.g. bias_nearest_seen_6-7 or mae_wildtype_10+. Ranges without a variant in them are left out | 
**omitted** | **BuiltList&lt;String&gt;** | Metrics that were asked for but are not in metrics: a cut-off at k needs at least k variants (a percentage cut-off at least one variant in the cut-off), Spearman at least 3, rankings need labels and predictions that vary, and results that are not finite are dropped | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


