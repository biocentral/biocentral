# ActiveLearningEvaluationResult

Bootstrapped metrics of a round's model on one set of variants

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**target** | **str** | Set of variants the metrics were computed on. candidates: the round&#39;s candidates; picked: the candidates the round chose, both with the predictions the round ranked them by, in every simulation that predicts values. train: the variants the model was trained on; validation: its validation split; landscape: the landscape variants it has not seen, all predicted by the round&#39;s trained model, in engineering simulations with a model | 
**iteration** | **int** | Round (one-indexed) of the model that was evaluated | 
**n_evaluated** | **int** | Number of variants evaluated | 
**metrics** | [**List[biotrainer_core.data_classes.BootstrappedMetric]**](biotrainer_core.data_classes.BootstrappedMetric.md) | Metrics defined for the size of the evaluated set | 
**omitted** | **List[str]** | Metrics that were asked for but are not in metrics: NDCG@k needs at least k variants (a percentage cut-off at least one variant in the cut-off), Spearman at least 3, rankings need labels and predictions that vary, and results that are not finite are dropped | [optional] 

## Example

```python
from biocentral_api._generated.models.active_learning_evaluation_result import ActiveLearningEvaluationResult

# TODO update the JSON string below
json = "{}"
# create an instance of ActiveLearningEvaluationResult from a JSON string
active_learning_evaluation_result_instance = ActiveLearningEvaluationResult.from_json(json)
# print the JSON string representation of the object
print(ActiveLearningEvaluationResult.to_json())

# convert the object into a dict
active_learning_evaluation_result_dict = active_learning_evaluation_result_instance.to_dict()
# create an instance of ActiveLearningEvaluationResult from a dict
active_learning_evaluation_result_from_dict = ActiveLearningEvaluationResult.from_dict(active_learning_evaluation_result_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


