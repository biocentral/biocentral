# ResidueComposition


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**count** | **int** | Number of occurrences in the sequence | 
**percent** | **float** | Percentage of the full sequence length | 

## Example

```python
from biocentral_api._generated.models.residue_composition import ResidueComposition

# TODO update the JSON string below
json = "{}"
# create an instance of ResidueComposition from a JSON string
residue_composition_instance = ResidueComposition.from_json(json)
# print the JSON string representation of the object
print(ResidueComposition.to_json())

# convert the object into a dict
residue_composition_dict = residue_composition_instance.to_dict()
# create an instance of ResidueComposition from a dict
residue_composition_from_dict = ResidueComposition.from_dict(residue_composition_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


