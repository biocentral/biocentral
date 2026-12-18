# UniProtResult

UniProt annotations for an analyzed protein. One sequence hash can map to multiple accessions, so there can be multiple entries.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**release** | **str** | UniProt release of the local database | [optional] 
**matched_by** | [**UniProtMatchType**](UniProtMatchType.md) |  | 
**entries** | [**List[UniProtEntry]**](UniProtEntry.md) |  | 

## Example

```python
from biocentral_api._generated.models.uni_prot_result import UniProtResult

# TODO update the JSON string below
json = "{}"
# create an instance of UniProtResult from a JSON string
uni_prot_result_instance = UniProtResult.from_json(json)
# print the JSON string representation of the object
print(UniProtResult.to_json())

# convert the object into a dict
uni_prot_result_dict = uni_prot_result_instance.to_dict()
# create an instance of UniProtResult from a dict
uni_prot_result_from_dict = UniProtResult.from_dict(uni_prot_result_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


