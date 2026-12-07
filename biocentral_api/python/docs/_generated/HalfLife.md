# HalfLife


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**hours** | **float** | Estimated half-life in hours, None if unknown | [optional] 
**is_lower_bound** | **bool** | True if the half-life is reported as &#39;&gt;hours&#39; | [optional] [default to False]

## Example

```python
from biocentral_api._generated.models.half_life import HalfLife

# TODO update the JSON string below
json = "{}"
# create an instance of HalfLife from a JSON string
half_life_instance = HalfLife.from_json(json)
# print the JSON string representation of the object
print(HalfLife.to_json())

# convert the object into a dict
half_life_dict = half_life_instance.to_dict()
# create an instance of HalfLife from a dict
half_life_from_dict = HalfLife.from_dict(half_life_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


