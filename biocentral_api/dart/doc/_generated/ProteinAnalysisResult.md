# biocentral_api.model.ProteinAnalysisResult

## Load the model package
```dart
import 'package:biocentral_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**seqId** | **String** | Sequence id of the analyzed protein | 
**sequence** | **String** | Analyzed sequence | 
**perplexity** | [**PerplexityResult**](PerplexityResult.md) | Perplexity of the sequence (seq2perplexity only contains a single entry under seq_id) | 
**protparam** | [**ProtParamResult**](ProtParamResult.md) | Physico-chemical parameters (ProtParam style) | 
**uniprot** | [**UniProtResult**](UniProtResult.md) | UniProt annotations (ground truth) from the local Swiss-Prot database | 
**conservation** | [**PerResidueClassOutput**](PerResidueClassOutput.md) |  | 
**secondaryStructure** | [**SecondaryStructureResult**](SecondaryStructureResult.md) |  | 
**binding** | [**BindingResult**](BindingResult.md) |  | 
**disorderSeth** | [**PerResidueValueOutput**](PerResidueValueOutput.md) |  | 
**disorderUdonpred** | [**PerResidueValueOutput**](PerResidueValueOutput.md) |  | 
**membraneTmbed** | [**PerResidueClassOutput**](PerResidueClassOutput.md) |  | 
**membraneLightAttention** | [**PerSequenceClassOutput**](PerSequenceClassOutput.md) |  | 
**subcellularLocalization** | [**PerSequenceClassOutput**](PerSequenceClassOutput.md) |  | 
**exotoxin** | [**PerSequenceClassOutput**](PerSequenceClassOutput.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


