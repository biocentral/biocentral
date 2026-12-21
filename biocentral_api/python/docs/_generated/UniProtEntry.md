# UniProtEntry

A single Swiss-Prot entry

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**accession** | **str** | Primary accession | 
**secondary_accessions** | **List[str]** |  | [optional] 
**entry_name** | **str** |  | 
**protein_name** | **str** |  | [optional] 
**gene_name** | **str** |  | [optional] 
**organism** | **str** |  | [optional] 
**taxonomy_id** | **int** |  | [optional] 
**sequence** | **str** |  | 
**features** | [**List[UniProtFeature]**](UniProtFeature.md) |  | [optional] 
**variants** | [**List[biotrainer_core.data_classes.AnnotatedVariant]**](biotrainer_core.data_classes.AnnotatedVariant.md) | Single-residue substitutions of the VARIANT (natural) and MUTAGEN (experimental) features, one per substitution, with the effect classified from the annotation | [optional] 
**comments** | [**List[UniProtComment]**](UniProtComment.md) |  | [optional] 
**keywords** | **List[str]** |  | [optional] 
**cross_references** | [**List[UniProtCrossReference]**](UniProtCrossReference.md) |  | [optional] 

## Example

```python
from biocentral_api._generated.models.uni_prot_entry import UniProtEntry

# TODO update the JSON string below
json = "{}"
# create an instance of UniProtEntry from a JSON string
uni_prot_entry_instance = UniProtEntry.from_json(json)
# print the JSON string representation of the object
print(UniProtEntry.to_json())

# convert the object into a dict
uni_prot_entry_dict = uni_prot_entry_instance.to_dict()
# create an instance of UniProtEntry from a dict
uni_prot_entry_from_dict = UniProtEntry.from_dict(uni_prot_entry_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


