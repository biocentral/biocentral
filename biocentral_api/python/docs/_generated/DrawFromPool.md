# DrawFromPool

Randomly draws candidates from the candidate pool.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**method** | **str** |  | [optional] [default to 'draw_from_pool']

## Example

```python
from biocentral_api._generated.models.draw_from_pool import DrawFromPool

# TODO update the JSON string below
json = "{}"
# create an instance of DrawFromPool from a JSON string
draw_from_pool_instance = DrawFromPool.from_json(json)
# print the JSON string representation of the object
print(DrawFromPool.to_json())

# convert the object into a dict
draw_from_pool_dict = draw_from_pool_instance.to_dict()
# create an instance of DrawFromPool from a dict
draw_from_pool_from_dict = DrawFromPool.from_dict(draw_from_pool_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


