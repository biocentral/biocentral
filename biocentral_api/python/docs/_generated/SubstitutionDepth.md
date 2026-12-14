# SubstitutionDepth

Distribution of the substitutions each candidate carries against its base

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**method** | **str** |  | [optional] [default to 'poisson']
**depth** | **int** | Substitutions per candidate | [optional] [default to 1]
**min_depth** | **int** |  | [optional] [default to 1]
**max_depth** | **int** |  | 
**mean** | **float** | Mean of the untruncated distribution | 

## Example

```python
from biocentral_api._generated.models.substitution_depth import SubstitutionDepth

# TODO update the JSON string below
json = "{}"
# create an instance of SubstitutionDepth from a JSON string
substitution_depth_instance = SubstitutionDepth.from_json(json)
# print the JSON string representation of the object
print(SubstitutionDepth.to_json())

# convert the object into a dict
substitution_depth_dict = substitution_depth_instance.to_dict()
# create an instance of SubstitutionDepth from a dict
substitution_depth_from_dict = SubstitutionDepth.from_dict(substitution_depth_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


