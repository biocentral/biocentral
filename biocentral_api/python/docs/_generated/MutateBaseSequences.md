# MutateBaseSequences

Mutates the base sequences of the iteration.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**substitution_depth** | [**SubstitutionDepth**](SubstitutionDepth.md) |  | [optional] 
**method** | **str** |  | [optional] [default to 'mutate_base_sequences']

## Example

```python
from biocentral_api._generated.models.mutate_base_sequences import MutateBaseSequences

# TODO update the JSON string below
json = "{}"
# create an instance of MutateBaseSequences from a JSON string
mutate_base_sequences_instance = MutateBaseSequences.from_json(json)
# print the JSON string representation of the object
print(MutateBaseSequences.to_json())

# convert the object into a dict
mutate_base_sequences_dict = mutate_base_sequences_instance.to_dict()
# create an instance of MutateBaseSequences from a dict
mutate_base_sequences_from_dict = MutateBaseSequences.from_dict(mutate_base_sequences_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


