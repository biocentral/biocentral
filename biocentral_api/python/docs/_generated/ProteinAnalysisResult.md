# ProteinAnalysisResult

Unified analysis of a single protein: all prediction models plus perplexity, one dedicated field per model.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**seq_id** | **str** | Sequence id of the analyzed protein | 
**sequence** | **str** | Analyzed sequence | 
**perplexity** | [**PerplexityResult**](PerplexityResult.md) | Perplexity of the sequence (seq2perplexity only contains a single entry under seq_id) | 
**protparam** | [**ProtParamResult**](ProtParamResult.md) | Physico-chemical parameters (ProtParam style) | 
**uniprot** | [**UniProtResult**](UniProtResult.md) | UniProt annotations (ground truth) from the local Swiss-Prot database | 
**conservation** | [**PerResidueClassOutput**](PerResidueClassOutput.md) |  | 
**secondary_structure** | [**SecondaryStructureResult**](SecondaryStructureResult.md) |  | 
**binding** | [**BindingResult**](BindingResult.md) |  | 
**disorder_seth** | [**PerResidueValueOutput**](PerResidueValueOutput.md) |  | 
**disorder_udonpred** | [**PerResidueValueOutput**](PerResidueValueOutput.md) |  | 
**membrane_tmbed** | [**PerResidueClassOutput**](PerResidueClassOutput.md) |  | 
**membrane_light_attention** | [**PerSequenceClassOutput**](PerSequenceClassOutput.md) |  | 
**subcellular_localization** | [**PerSequenceClassOutput**](PerSequenceClassOutput.md) |  | 
**exotoxin** | [**PerSequenceClassOutput**](PerSequenceClassOutput.md) |  | 

## Example

```python
from biocentral_api._generated.models.protein_analysis_result import ProteinAnalysisResult

# TODO update the JSON string below
json = "{}"
# create an instance of ProteinAnalysisResult from a JSON string
protein_analysis_result_instance = ProteinAnalysisResult.from_json(json)
# print the JSON string representation of the object
print(ProteinAnalysisResult.to_json())

# convert the object into a dict
protein_analysis_result_dict = protein_analysis_result_instance.to_dict()
# create an instance of ProteinAnalysisResult from a dict
protein_analysis_result_from_dict = ProteinAnalysisResult.from_dict(protein_analysis_result_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


