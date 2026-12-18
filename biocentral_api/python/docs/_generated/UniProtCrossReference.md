# UniProtCrossReference


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**database** | **str** | Database name, e.g. PDB | 
**identifier** | **str** |  | 
**properties** | **List[str]** | Additional fields, e.g. method, resolution, chains | [optional] 

## Example

```python
from biocentral_api._generated.models.uni_prot_cross_reference import UniProtCrossReference

# TODO update the JSON string below
json = "{}"
# create an instance of UniProtCrossReference from a JSON string
uni_prot_cross_reference_instance = UniProtCrossReference.from_json(json)
# print the JSON string representation of the object
print(UniProtCrossReference.to_json())

# convert the object into a dict
uni_prot_cross_reference_dict = uni_prot_cross_reference_instance.to_dict()
# create an instance of UniProtCrossReference from a dict
uni_prot_cross_reference_from_dict = UniProtCrossReference.from_dict(uni_prot_cross_reference_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


