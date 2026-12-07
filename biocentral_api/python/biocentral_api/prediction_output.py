from typing import Union

from ._generated import (
    MutationOutput,
    PerResidueClassOutput,
    PerResidueValueOutput,
    PerSequenceClassOutput,
    PerSequenceValueOutput,
)

# Typed output of a prediction model for a single sequence (distinguish via isinstance or the `kind` field)
PredictionOutput = Union[
    PerResidueClassOutput,
    PerResidueValueOutput,
    PerSequenceClassOutput,
    PerSequenceValueOutput,
    MutationOutput,
]
