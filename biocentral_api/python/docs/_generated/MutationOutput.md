# MutationOutput

Mutation-based output (single amino acid variants).

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**kind** | **str** |  | [optional] [default to 'mutation']
**output** | [**ModelOutputMetaData**](ModelOutputMetaData.md) | Metadata of the output | 
**values** | [**List[MutationScore]**](MutationScore.md) | Mutation scores | 

## Example

```python
from biocentral_api._generated.models.mutation_output import MutationOutput

# TODO update the JSON string below
json = "{}"
# create an instance of MutationOutput from a JSON string
mutation_output_instance = MutationOutput.from_json(json)
# print the JSON string representation of the object
print(MutationOutput.to_json())

# convert the object into a dict
mutation_output_dict = mutation_output_instance.to_dict()
# create an instance of MutationOutput from a dict
mutation_output_from_dict = MutationOutput.from_dict(mutation_output_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


