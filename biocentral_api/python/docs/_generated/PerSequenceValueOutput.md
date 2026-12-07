# PerSequenceValueOutput

Per-sequence continuous output.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**kind** | **str** |  | [optional] [default to 'per_sequence_value']
**output** | [**ModelOutputMetaData**](ModelOutputMetaData.md) | Metadata of the output, including value range and unit | 
**values** | **float** | Value of the sequence | 

## Example

```python
from biocentral_api._generated.models.per_sequence_value_output import PerSequenceValueOutput

# TODO update the JSON string below
json = "{}"
# create an instance of PerSequenceValueOutput from a JSON string
per_sequence_value_output_instance = PerSequenceValueOutput.from_json(json)
# print the JSON string representation of the object
print(PerSequenceValueOutput.to_json())

# convert the object into a dict
per_sequence_value_output_dict = per_sequence_value_output_instance.to_dict()
# create an instance of PerSequenceValueOutput from a dict
per_sequence_value_output_from_dict = PerSequenceValueOutput.from_dict(per_sequence_value_output_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


