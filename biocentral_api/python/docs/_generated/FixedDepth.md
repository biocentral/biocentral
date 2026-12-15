# FixedDepth

Every candidate has the same number of substitutions.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**method** | **str** |  | [optional] [default to 'fixed']
**depth** | **int** | Substitutions per candidate | [optional] [default to 1]

## Example

```python
from biocentral_api._generated.models.fixed_depth import FixedDepth

# TODO update the JSON string below
json = "{}"
# create an instance of FixedDepth from a JSON string
fixed_depth_instance = FixedDepth.from_json(json)
# print the JSON string representation of the object
print(FixedDepth.to_json())

# convert the object into a dict
fixed_depth_dict = fixed_depth_instance.to_dict()
# create an instance of FixedDepth from a dict
fixed_depth_from_dict = FixedDepth.from_dict(fixed_depth_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


