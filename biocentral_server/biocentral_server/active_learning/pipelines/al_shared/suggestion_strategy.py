"""How an iteration turns embedded training and candidate data into suggestions."""

from abc import ABC, abstractmethod
from typing import List

from junban import PipelineStep

from ...al_config import ActiveLearningModelType
from .al_context import ALContext
from .steps import (
    AcquisitionStep,
    BatchSelectionStep,
    InferenceStep,
    RandomInferenceStep,
    TrainModelStep,
)


class SuggestionStrategy(ABC):
    """Chooses which candidates to suggest: scores each candidate with a prediction, an
    uncertainty and an acquisition score, and picks the best.

    A strategy that trains a model leaves it in the context as the iteration's trained
    model.
    """

    @abstractmethod
    def steps(self) -> List[PipelineStep[ALContext]]:
        """The pipeline steps, from the embedded data to the suggestions."""


class UCBSuggestionStrategy(SuggestionStrategy):
    """Trains a biotrainer model and picks the candidates with the highest upper confidence
    bound."""

    def steps(self) -> List[PipelineStep[ALContext]]:
        return [
            TrainModelStep(),
            InferenceStep(),
            AcquisitionStep(),
            BatchSelectionStep(),
        ]


class RandomSuggestionStrategy(SuggestionStrategy):
    """The random baseline, which trains no model."""

    def steps(self) -> List[PipelineStep[ALContext]]:
        return [RandomInferenceStep(), AcquisitionStep(), BatchSelectionStep()]


def suggestion_strategy(model_type: ActiveLearningModelType) -> SuggestionStrategy:
    match model_type:
        case ActiveLearningModelType.RANDOM:
            return RandomSuggestionStrategy()
        case ActiveLearningModelType.GAUSSIAN_PROCESS | ActiveLearningModelType.FNN_MCD:
            return UCBSuggestionStrategy()
    raise ValueError(f"No suggestion strategy for the model type {model_type}!")
