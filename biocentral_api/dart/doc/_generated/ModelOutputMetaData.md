# biocentral_api.model.ModelOutputMetaData

## Load the model package
```dart
import 'package:biocentral_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**name** | **String** | Name of the output | 
**description** | **String** | Description of the output | 
**outputType** | [**OutputType**](OutputType.md) | Type of output | 
**valueType** | **String** | Type of output values | 
**classes** | [**BuiltList&lt;OutputClass&gt;**](OutputClass.md) | List of output classes for categorical outputs | [optional] 
**valueRange** | [**BuiltList&lt;JsonObject&gt;**](JsonObject.md) | Value range of predictions for continuous outputs | [optional] 
**unit** | **String** | Optional unit for numerical outputs | [optional] 
**higherIs** | **String** | Interpretation of higher values for continuous outputs (e.g. 'ordered' or 'disordered') | [optional] 
**threshold** | **num** | Optional threshold separating two interpretations of a continuous output | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


