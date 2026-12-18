# UniProtComment


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**topic** | **str** | Comment topic, e.g. FUNCTION, SUBCELLULAR LOCATION, PTM | 
**text** | **str** |  | 

## Example

```python
from biocentral_api._generated.models.uni_prot_comment import UniProtComment

# TODO update the JSON string below
json = "{}"
# create an instance of UniProtComment from a JSON string
uni_prot_comment_instance = UniProtComment.from_json(json)
# print the JSON string representation of the object
print(UniProtComment.to_json())

# convert the object into a dict
uni_prot_comment_dict = uni_prot_comment_instance.to_dict()
# create an instance of UniProtComment from a dict
uni_prot_comment_from_dict = UniProtComment.from_dict(uni_prot_comment_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


