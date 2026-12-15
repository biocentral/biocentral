# MutationGenerationStrategy

How the candidates to score are picked. Mutating strategies draw their substitutions within the design space of the campaign.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**method** | **str** |  | [optional] [default to 'mutate_best_measured']
**substitution_depth** | [**SubstitutionDepth**](SubstitutionDepth.md) |  | [optional] 
**top_k** | **int** | Number of best variants to mutate, all if omitted | [optional] 

## Example

```python
from biocentral_api._generated.models.mutation_generation_strategy import MutationGenerationStrategy

# TODO update the JSON string below
json = "{}"
# create an instance of MutationGenerationStrategy from a JSON string
mutation_generation_strategy_instance = MutationGenerationStrategy.from_json(json)
# print the JSON string representation of the object
print(MutationGenerationStrategy.to_json())

# convert the object into a dict
mutation_generation_strategy_dict = mutation_generation_strategy_instance.to_dict()
# create an instance of MutationGenerationStrategy from a dict
mutation_generation_strategy_from_dict = MutationGenerationStrategy.from_dict(mutation_generation_strategy_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


