# biocentral_api.model.ProtParamResult

## Load the model package
```dart
import 'package:biocentral_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**length** | **int** | Number of amino acids (including ambiguous residues) | 
**nAnalyzed** | **int** | Number of unambiguous residues used for the parameters below | 
**composition** | [**BuiltMap&lt;String, ResidueComposition&gt;**](ResidueComposition.md) | One-letter code -> count and percentage, including U, O, B, Z and X (all other characters are reported as X) | 
**molecularWeight** | **num** | Molecular weight in Da | 
**theoreticalPi** | **num** | Theoretical isoelectric point | 
**nNegative** | **int** | Total number of negatively charged residues (Asp + Glu) | 
**nPositive** | **int** | Total number of positively charged residues (Arg + Lys) | 
**atomicComposition** | **BuiltMap&lt;String, int&gt;** | Element -> number of atoms | 
**formula** | **String** | Chemical formula | 
**nAtoms** | **int** | Total number of atoms | 
**extinctionCystines** | [**ExtinctionCoefficient**](ExtinctionCoefficient.md) | Assuming all pairs of Cys residues form cystines | 
**extinctionReduced** | [**ExtinctionCoefficient**](ExtinctionCoefficient.md) | Assuming all Cys residues are reduced | 
**nTerminalResidue** | **String** | N-terminal residue of the sequence | 
**halfLifeMammalian** | [**HalfLife**](HalfLife.md) | Mammalian reticulocytes, in vitro | 
**halfLifeYeast** | [**HalfLife**](HalfLife.md) | Yeast, in vivo | 
**halfLifeEColi** | [**HalfLife**](HalfLife.md) | Escherichia coli, in vivo | 
**instabilityIndex** | **num** | Instability index (II) | 
**isStable** | **bool** | Protein is classified as stable (II < 40) | 
**aliphaticIndex** | **num** | Aliphatic index | 
**gravy** | **num** | Grand average of hydropathicity (GRAVY) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


