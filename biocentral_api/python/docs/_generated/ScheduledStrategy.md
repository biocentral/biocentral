# ScheduledStrategy

A mutation generation strategy and the first round it applies to.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**from_round** | **int** | First round the strategy applies to | 
**strategy** | [**Strategy**](Strategy.md) |  | 

## Example

```python
from biocentral_api._generated.models.scheduled_strategy import ScheduledStrategy

# TODO update the JSON string below
json = "{}"
# create an instance of ScheduledStrategy from a JSON string
scheduled_strategy_instance = ScheduledStrategy.from_json(json)
# print the JSON string representation of the object
print(ScheduledStrategy.to_json())

# convert the object into a dict
scheduled_strategy_dict = scheduled_strategy_instance.to_dict()
# create an instance of ScheduledStrategy from a dict
scheduled_strategy_from_dict = ScheduledStrategy.from_dict(scheduled_strategy_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


