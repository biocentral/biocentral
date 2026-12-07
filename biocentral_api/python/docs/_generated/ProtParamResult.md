# ProtParamResult

Physico-chemical parameters in the style of Expasy ProtParam (computed with Biopython).  Ambiguous or non-standard residues (X, B, Z, U, O, J, ...) are skipped for all parameters except length and composition, where they are reported like in ProtParam.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**length** | **int** | Number of amino acids (including ambiguous residues) | 
**n_analyzed** | **int** | Number of unambiguous residues used for the parameters below | 
**composition** | [**Dict[str, ResidueComposition]**](ResidueComposition.md) | One-letter code -&gt; count and percentage, including U, O, B, Z and X (all other characters are reported as X) | 
**molecular_weight** | **float** | Molecular weight in Da | 
**theoretical_pi** | **float** | Theoretical isoelectric point | 
**n_negative** | **int** | Total number of negatively charged residues (Asp + Glu) | 
**n_positive** | **int** | Total number of positively charged residues (Arg + Lys) | 
**atomic_composition** | **Dict[str, int]** | Element -&gt; number of atoms | 
**formula** | **str** | Chemical formula | 
**n_atoms** | **int** | Total number of atoms | 
**extinction_cystines** | [**ExtinctionCoefficient**](ExtinctionCoefficient.md) | Assuming all pairs of Cys residues form cystines | 
**extinction_reduced** | [**ExtinctionCoefficient**](ExtinctionCoefficient.md) | Assuming all Cys residues are reduced | 
**n_terminal_residue** | **str** | N-terminal residue of the sequence | 
**half_life_mammalian** | [**HalfLife**](HalfLife.md) | Mammalian reticulocytes, in vitro | 
**half_life_yeast** | [**HalfLife**](HalfLife.md) | Yeast, in vivo | 
**half_life_e_coli** | [**HalfLife**](HalfLife.md) | Escherichia coli, in vivo | 
**instability_index** | **float** | Instability index (II) | 
**is_stable** | **bool** | Protein is classified as stable (II &lt; 40) | 
**aliphatic_index** | **float** | Aliphatic index | 
**gravy** | **float** | Grand average of hydropathicity (GRAVY) | 

## Example

```python
from biocentral_api._generated.models.prot_param_result import ProtParamResult

# TODO update the JSON string below
json = "{}"
# create an instance of ProtParamResult from a JSON string
prot_param_result_instance = ProtParamResult.from_json(json)
# print the JSON string representation of the object
print(ProtParamResult.to_json())

# convert the object into a dict
prot_param_result_dict = prot_param_result_instance.to_dict()
# create an instance of ProtParamResult from a dict
prot_param_result_from_dict = ProtParamResult.from_dict(prot_param_result_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


