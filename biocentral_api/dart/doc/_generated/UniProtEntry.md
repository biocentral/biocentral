# biocentral_api.model.UniProtEntry

## Load the model package
```dart
import 'package:biocentral_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**accession** | **String** | Primary accession | 
**secondaryAccessions** | **BuiltList&lt;String&gt;** |  | [optional] 
**entryName** | **String** |  | 
**proteinName** | **String** |  | [optional] 
**geneName** | **String** |  | [optional] 
**organism** | **String** |  | [optional] 
**taxonomyId** | **int** |  | [optional] 
**sequence** | **String** |  | 
**features** | [**BuiltList&lt;UniProtFeature&gt;**](UniProtFeature.md) |  | [optional] 
**variants** | [**BuiltList&lt;AnnotatedVariant&gt;**](AnnotatedVariant.md) | Single-residue substitutions of the VARIANT (natural) and MUTAGEN (experimental) features, one per substitution, with the effect classified from the annotation | [optional] 
**comments** | [**BuiltList&lt;UniProtComment&gt;**](UniProtComment.md) |  | [optional] 
**keywords** | **BuiltList&lt;String&gt;** |  | [optional] 
**crossReferences** | [**BuiltList&lt;UniProtCrossReference&gt;**](UniProtCrossReference.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


