# UniformDepth

Every depth from min_depth to max_depth is equally likely.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**method** | **str** |  | [optional] [default to 'uniform']
**min_depth** | **int** |  | [optional] [default to 1]
**max_depth** | **int** |  | 

## Example

```python
from biocentral_api._generated.models.uniform_depth import UniformDepth

# TODO update the JSON string below
json = "{}"
# create an instance of UniformDepth from a JSON string
uniform_depth_instance = UniformDepth.from_json(json)
# print the JSON string representation of the object
print(UniformDepth.to_json())

# convert the object into a dict
uniform_depth_dict = uniform_depth_instance.to_dict()
# create an instance of UniformDepth from a dict
uniform_depth_from_dict = UniformDepth.from_dict(uniform_depth_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


