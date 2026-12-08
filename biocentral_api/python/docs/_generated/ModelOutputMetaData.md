# ModelOutputMetaData


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**name** | **str** | Name of the output | 
**description** | **str** | Description of the output | 
**output_type** | [**OutputType**](OutputType.md) | Type of output | 
**value_type** | **str** | Type of output values | 
**classes** | [**List[OutputClass]**](OutputClass.md) | List of output classes for categorical outputs | [optional] 
**value_range** | **List[object]** | Value range of predictions for continuous outputs | [optional] 
**unit** | **str** | Optional unit for numerical outputs | [optional] 
**higher_is** | **str** | Interpretation of higher values for continuous outputs (e.g. &#39;ordered&#39; or &#39;disordered&#39;) | [optional] 
**threshold** | **float** | Optional threshold separating two interpretations of a continuous output | [optional] 

## Example

```python
from biocentral_api._generated.models.model_output_meta_data import ModelOutputMetaData

# TODO update the JSON string below
json = "{}"
# create an instance of ModelOutputMetaData from a JSON string
model_output_meta_data_instance = ModelOutputMetaData.from_json(json)
# print the JSON string representation of the object
print(ModelOutputMetaData.to_json())

# convert the object into a dict
model_output_meta_data_dict = model_output_meta_data_instance.to_dict()
# create an instance of ModelOutputMetaData from a dict
model_output_meta_data_from_dict = ModelOutputMetaData.from_dict(model_output_meta_data_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


