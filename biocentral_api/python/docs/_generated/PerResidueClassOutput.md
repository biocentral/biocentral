# PerResidueClassOutput

Per-residue categorical output. One class shortcut per residue (string aligned to the sequence).

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**kind** | **str** |  | [optional] [default to 'per_residue_class']
**output** | [**ModelOutputMetaData**](ModelOutputMetaData.md) | Metadata of the output, including its classes | 
**values** | **str** | Class shortcuts, one character per residue | 

## Example

```python
from biocentral_api._generated.models.per_residue_class_output import PerResidueClassOutput

# TODO update the JSON string below
json = "{}"
# create an instance of PerResidueClassOutput from a JSON string
per_residue_class_output_instance = PerResidueClassOutput.from_json(json)
# print the JSON string representation of the object
print(PerResidueClassOutput.to_json())

# convert the object into a dict
per_residue_class_output_dict = per_residue_class_output_instance.to_dict()
# create an instance of PerResidueClassOutput from a dict
per_residue_class_output_from_dict = PerResidueClassOutput.from_dict(per_residue_class_output_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


