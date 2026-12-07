# PerSequenceClassOutput

Per-sequence categorical output.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**kind** | **str** |  | [optional] [default to 'per_sequence_class']
**output** | [**ModelOutputMetaData**](ModelOutputMetaData.md) | Metadata of the output, including its classes | 
**values** | **str** | Class shortcut | 

## Example

```python
from biocentral_api._generated.models.per_sequence_class_output import PerSequenceClassOutput

# TODO update the JSON string below
json = "{}"
# create an instance of PerSequenceClassOutput from a JSON string
per_sequence_class_output_instance = PerSequenceClassOutput.from_json(json)
# print the JSON string representation of the object
print(PerSequenceClassOutput.to_json())

# convert the object into a dict
per_sequence_class_output_dict = per_sequence_class_output_instance.to_dict()
# create an instance of PerSequenceClassOutput from a dict
per_sequence_class_output_from_dict = PerSequenceClassOutput.from_dict(per_sequence_class_output_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


