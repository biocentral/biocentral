# PoissonDepth

Depths follow a Poisson distribution, truncated to 1..max_depth.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**method** | **str** |  | [optional] [default to 'poisson']
**mean** | **float** | Mean of the untruncated distribution | 
**max_depth** | **int** |  | 

## Example

```python
from biocentral_api._generated.models.poisson_depth import PoissonDepth

# TODO update the JSON string below
json = "{}"
# create an instance of PoissonDepth from a JSON string
poisson_depth_instance = PoissonDepth.from_json(json)
# print the JSON string representation of the object
print(PoissonDepth.to_json())

# convert the object into a dict
poisson_depth_dict = poisson_depth_instance.to_dict()
# create an instance of PoissonDepth from a dict
poisson_depth_from_dict = PoissonDepth.from_dict(poisson_depth_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


