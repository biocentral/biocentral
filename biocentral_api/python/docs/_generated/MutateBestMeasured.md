# MutateBestMeasured

Mutates the best variants measured so far, ranked by label.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**substitution_depth** | [**SubstitutionDepth**](SubstitutionDepth.md) |  | [optional] 
**method** | **str** |  | [optional] [default to 'mutate_best_measured']
**top_k** | **int** | Number of best variants to mutate, all if omitted | [optional] 

## Example

```python
from biocentral_api._generated.models.mutate_best_measured import MutateBestMeasured

# TODO update the JSON string below
json = "{}"
# create an instance of MutateBestMeasured from a JSON string
mutate_best_measured_instance = MutateBestMeasured.from_json(json)
# print the JSON string representation of the object
print(MutateBestMeasured.to_json())

# convert the object into a dict
mutate_best_measured_dict = mutate_best_measured_instance.to_dict()
# create an instance of MutateBestMeasured from a dict
mutate_best_measured_from_dict = MutateBestMeasured.from_dict(mutate_best_measured_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


