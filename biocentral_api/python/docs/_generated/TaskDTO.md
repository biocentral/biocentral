# TaskDTO


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**status** | [**TaskStatus**](TaskStatus.md) |  | 
**error** | **str** |  | [optional] 
**perplexity_result** | [**PerplexityResult**](PerplexityResult.md) |  | [optional] 
**protein_analysis_results** | [**List[ProteinAnalysisResult]**](ProteinAnalysisResult.md) |  | [optional] 
**predictions** | **Dict[str, List[TaskDTOPredictionsValueInner]]** |  | [optional] 
**biotrainer_update** | [**biotrainer_core.data_classes.BiotrainerModelUpdate**](biotrainer_core.data_classes.BiotrainerModelUpdate.md) |  | [optional] 
**biocentral_model_result** | [**BiocentralModelResult**](BiocentralModelResult.md) |  | [optional] 
**biotrainer_inference_result** | [**biotrainer_core.data_classes.BiotrainerInferenceResult**](biotrainer_core.data_classes.BiotrainerInferenceResult.md) |  | [optional] 
**embedding_progress** | [**EmbeddingProgress**](EmbeddingProgress.md) |  | [optional] 
**embedded_sequences** | **Dict[str, str]** |  | [optional] 
**embeddings** | [**List[biotrainer_core.data_classes.SequenceData]**](biotrainer_core.data_classes.SequenceData.md) |  | [optional] 
**embeddings_file** | **str** |  | [optional] 
**clustered_data** | **Dict[str, List[str]]** |  | [optional] 
**projection_result** | [**ProjectionResult**](ProjectionResult.md) |  | [optional] 
**al_iteration_result** | [**ActiveLearningIterationResult**](ActiveLearningIterationResult.md) |  | [optional] 
**al_simulation_result** | [**ActiveLearningScreeningSimulationResult**](ActiveLearningScreeningSimulationResult.md) |  | [optional] 
**al_validation_ids** | **List[str]** |  | [optional] 

## Example

```python
from biocentral_api._generated.models.task_dto import TaskDTO

# TODO update the JSON string below
json = "{}"
# create an instance of TaskDTO from a JSON string
task_dto_instance = TaskDTO.from_json(json)
# print the JSON string representation of the object
print(TaskDTO.to_json())

# convert the object into a dict
task_dto_dict = task_dto_instance.to_dict()
# create an instance of TaskDTO from a dict
task_dto_from_dict = TaskDTO.from_dict(task_dto_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


