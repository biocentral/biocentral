# ProteinAnalysisRequest


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**sequence_data** | **Dict[str, str]** | Dictionary mapping sequence IDs to their amino acid sequence strings | 
**plm_name** | **str** | Name of the PLM to use for the perplexity calculation (default: ESM-2 650M) | [optional] [default to 'facebook/esm2_t33_650M_UR50D']

## Example

```python
from biocentral_api._generated.models.protein_analysis_request import ProteinAnalysisRequest

# TODO update the JSON string below
json = "{}"
# create an instance of ProteinAnalysisRequest from a JSON string
protein_analysis_request_instance = ProteinAnalysisRequest.from_json(json)
# print the JSON string representation of the object
print(ProteinAnalysisRequest.to_json())

# convert the object into a dict
protein_analysis_request_dict = protein_analysis_request_instance.to_dict()
# create an instance of ProteinAnalysisRequest from a dict
protein_analysis_request_from_dict = ProteinAnalysisRequest.from_dict(protein_analysis_request_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


