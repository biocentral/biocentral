# ExtinctionCoefficient


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**coefficient** | **float** | Extinction coefficient in M-1 cm-1 at 280 nm, measured in water | 
**abs_01_percent** | **float** | Absorbance of a 0.1% (1 g/l) solution | 

## Example

```python
from biocentral_api._generated.models.extinction_coefficient import ExtinctionCoefficient

# TODO update the JSON string below
json = "{}"
# create an instance of ExtinctionCoefficient from a JSON string
extinction_coefficient_instance = ExtinctionCoefficient.from_json(json)
# print the JSON string representation of the object
print(ExtinctionCoefficient.to_json())

# convert the object into a dict
extinction_coefficient_dict = extinction_coefficient_instance.to_dict()
# create an instance of ExtinctionCoefficient from a dict
extinction_coefficient_from_dict = ExtinctionCoefficient.from_dict(extinction_coefficient_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


