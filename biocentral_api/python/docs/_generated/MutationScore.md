# MutationScore


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**mutation** | [**biotrainer_core.data_classes.Mutation**](biotrainer_core.data_classes.Mutation.md) | Single amino acid variant | 
**value** | **float** | Score of the mutation | 

## Example

```python
from biocentral_api._generated.models.mutation_score import MutationScore

# TODO update the JSON string below
json = "{}"
# create an instance of MutationScore from a JSON string
mutation_score_instance = MutationScore.from_json(json)
# print the JSON string representation of the object
print(MutationScore.to_json())

# convert the object into a dict
mutation_score_dict = mutation_score_instance.to_dict()
# create an instance of MutationScore from a dict
mutation_score_from_dict = MutationScore.from_dict(mutation_score_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


