# PerResidueValueOutput

Per-residue continuous output. One value per residue.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**kind** | **str** |  | [optional] [default to 'per_residue_value']
**output** | [**ModelOutputMetaData**](ModelOutputMetaData.md) | Metadata of the output, including value range and unit | 
**values** | **List[float]** | One value per residue | 

## Example

```python
from biocentral_api._generated.models.per_residue_value_output import PerResidueValueOutput

# TODO update the JSON string below
json = "{}"
# create an instance of PerResidueValueOutput from a JSON string
per_residue_value_output_instance = PerResidueValueOutput.from_json(json)
# print the JSON string representation of the object
print(PerResidueValueOutput.to_json())

# convert the object into a dict
per_residue_value_output_dict = per_residue_value_output_instance.to_dict()
# create an instance of PerResidueValueOutput from a dict
per_residue_value_output_from_dict = PerResidueValueOutput.from_dict(per_residue_value_output_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


