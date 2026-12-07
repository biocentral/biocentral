# BindingResult

BindEmbed

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**metal** | [**PerResidueClassOutput**](PerResidueClassOutput.md) |  | 
**nucleic** | [**PerResidueClassOutput**](PerResidueClassOutput.md) |  | 
**small** | [**PerResidueClassOutput**](PerResidueClassOutput.md) |  | 

## Example

```python
from biocentral_api._generated.models.binding_result import BindingResult

# TODO update the JSON string below
json = "{}"
# create an instance of BindingResult from a JSON string
binding_result_instance = BindingResult.from_json(json)
# print the JSON string representation of the object
print(BindingResult.to_json())

# convert the object into a dict
binding_result_dict = binding_result_instance.to_dict()
# create an instance of BindingResult from a dict
binding_result_from_dict = BindingResult.from_dict(binding_result_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


