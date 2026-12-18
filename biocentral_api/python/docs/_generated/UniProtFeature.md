# UniProtFeature

A UniProt sequence feature, positions are 1-based and inclusive (UniProt numbering)

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**type** | **str** | UniProt feature type, e.g. SIGNAL, DOMAIN, BINDING, HELIX | 
**start** | **int** |  | 
**end** | **int** |  | 
**description** | **str** | UniProt note, e.g. &#39;G -&gt; A (in dbSNP:rs1)&#39; for variants | [optional] 
**feature_id** | **str** | UniProt feature identifier, e.g. VAR_000001 | [optional] 
**evidence** | **str** | Evidence codes (ECO) | [optional] 
**original** | **str** | Original residue(s), parsed for VARIANT and MUTAGEN | [optional] 
**variation** | **str** | Replacement residue(s), parsed for VARIANT and MUTAGEN | [optional] 

## Example

```python
from biocentral_api._generated.models.uni_prot_feature import UniProtFeature

# TODO update the JSON string below
json = "{}"
# create an instance of UniProtFeature from a JSON string
uni_prot_feature_instance = UniProtFeature.from_json(json)
# print the JSON string representation of the object
print(UniProtFeature.to_json())

# convert the object into a dict
uni_prot_feature_dict = uni_prot_feature_instance.to_dict()
# create an instance of UniProtFeature from a dict
uni_prot_feature_from_dict = UniProtFeature.from_dict(uni_prot_feature_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


