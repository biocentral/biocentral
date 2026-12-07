# TaskDTOPredictionsValueInner


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**kind** | **str** |  | [optional] [default to 'mutation']
**output** | [**ModelOutputMetaData**](ModelOutputMetaData.md) | Metadata of the output | 
**values** | [**List[MutationScore]**](MutationScore.md) | Mutation scores | 

## Example

```python
from biocentral_api._generated.models.task_dto_predictions_value_inner import TaskDTOPredictionsValueInner

# TODO update the JSON string below
json = "{}"
# create an instance of TaskDTOPredictionsValueInner from a JSON string
task_dto_predictions_value_inner_instance = TaskDTOPredictionsValueInner.from_json(json)
# print the JSON string representation of the object
print(TaskDTOPredictionsValueInner.to_json())

# convert the object into a dict
task_dto_predictions_value_inner_dict = task_dto_predictions_value_inner_instance.to_dict()
# create an instance of TaskDTOPredictionsValueInner from a dict
task_dto_predictions_value_inner_from_dict = TaskDTOPredictionsValueInner.from_dict(task_dto_predictions_value_inner_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


