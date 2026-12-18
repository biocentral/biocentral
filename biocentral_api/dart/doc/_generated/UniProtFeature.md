# biocentral_api.model.UniProtFeature

## Load the model package
```dart
import 'package:biocentral_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**type** | **String** | UniProt feature type, e.g. SIGNAL, DOMAIN, BINDING, HELIX | 
**start** | **int** |  | 
**end** | **int** |  | 
**description** | **String** | UniProt note, e.g. 'G -> A (in dbSNP:rs1)' for variants | [optional] 
**featureId** | **String** | UniProt feature identifier, e.g. VAR_000001 | [optional] 
**evidence** | **String** | Evidence codes (ECO) | [optional] 
**original** | **String** | Original residue(s), parsed for VARIANT and MUTAGEN | [optional] 
**variation** | **String** | Replacement residue(s), parsed for VARIANT and MUTAGEN | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


