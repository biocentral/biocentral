# SubstitutionExclusions

Residues the generator must not introduce, a compact alternative to allowed_substitutions

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**everywhere** | **str** | Residues excluded at every position, e.g. &#39;CP&#39; | [optional] [default to '']
**at_positions** | **Dict[str, str]** | Residues excluded at single one-indexed positions, e.g. {15: &#39;W&#39;} | [optional] 

## Example

```python
from biocentral_api._generated.models.substitution_exclusions import SubstitutionExclusions

# TODO update the JSON string below
json = "{}"
# create an instance of SubstitutionExclusions from a JSON string
substitution_exclusions_instance = SubstitutionExclusions.from_json(json)
# print the JSON string representation of the object
print(SubstitutionExclusions.to_json())

# convert the object into a dict
substitution_exclusions_dict = substitution_exclusions_instance.to_dict()
# create an instance of SubstitutionExclusions from a dict
substitution_exclusions_from_dict = SubstitutionExclusions.from_dict(substitution_exclusions_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


