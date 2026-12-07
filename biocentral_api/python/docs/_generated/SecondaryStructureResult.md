# SecondaryStructureResult

ProtT5SecondaryStructure

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**d3** | [**PerResidueClassOutput**](PerResidueClassOutput.md) | 3-state secondary structure (d3_Yhat) | 
**d8** | [**PerResidueClassOutput**](PerResidueClassOutput.md) | 8-state DSSP secondary structure (d8_Yhat) | 

## Example

```python
from biocentral_api._generated.models.secondary_structure_result import SecondaryStructureResult

# TODO update the JSON string below
json = "{}"
# create an instance of SecondaryStructureResult from a JSON string
secondary_structure_result_instance = SecondaryStructureResult.from_json(json)
# print the JSON string representation of the object
print(SecondaryStructureResult.to_json())

# convert the object into a dict
secondary_structure_result_dict = secondary_structure_result_instance.to_dict()
# create an instance of SecondaryStructureResult from a dict
secondary_structure_result_from_dict = SecondaryStructureResult.from_dict(secondary_structure_result_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


