from typing import List, Literal, Optional
from pydantic import BaseModel, Field

from biotrainer_core.data_classes import BootstrappedMetric

from .biocentral_model_result import BiocentralModelResult


class ActiveLearningResult(BaseModel):
    entity_id: str = Field(description="Entity identifier")
    prediction: str = Field(description="Predicted value")
    uncertainty: float = Field(description="Uncertainty of the prediction")
    score: float = Field(
        description="Score of the entity for using it for the next iteration"
    )


class ActiveLearningIterationResult(BaseModel):
    iteration: int = Field(
        description="Iteration number (one-indexed for simulations, "
        "otherwise matches the given number in the iteration config)"
    )
    results: List[ActiveLearningResult] = Field(
        description="List of active learning results"
    )
    suggestions: List[str] = Field(
        description="List of suggested entity IDs for next iteration"
    )


class ActiveLearningEvaluationResult(BaseModel):
    """Bootstrapped metrics of a round's model on one set of variants"""

    target: Literal["train", "validation", "landscape", "candidates", "picked"] = Field(
        description="Set of variants the metrics were computed on. candidates: the "
        "round's candidates; picked: the candidates the round chose, both with the "
        "predictions the round ranked them by, in every simulation that predicts values. "
        "train: the variants the model was trained on; validation: its validation split; "
        "landscape: the landscape variants it has not seen, all predicted by the round's "
        "trained model, in engineering simulations with a model"
    )
    iteration: int = Field(
        description="Round (one-indexed) of the model that was evaluated"
    )
    n_evaluated: int = Field(description="Number of variants evaluated")
    metrics: List[BootstrappedMetric] = Field(
        description="Metrics defined for the size of the evaluated set: mae, rmse, "
        "spearman and ndcg_k, and for the landscape precision_top_k (share of the k "
        "variants predicted best that are among the k best) and bias_top_k and mae_top_k "
        "(error on the k best). k is a number of variants or a percentage of the set, "
        "e.g. 10 or 10pct. The landscape also has mae_<to>_<group> and bias_<to>_<group>, "
        "the error on the variants within a range of mutational distances to the closest "
        "variant the model has seen (to is nearest_seen) or to the wildtype (to is "
        "wildtype), e.g. bias_nearest_seen_6-7 or mae_wildtype_10+. Ranges without a "
        "variant in them are left out"
    )
    omitted: List[str] = Field(
        default_factory=list,
        description="Metrics that were asked for but are not in metrics: a cut-off at k "
        "needs at least k variants (a percentage cut-off at least one variant in the "
        "cut-off), Spearman at least 3, rankings need labels and predictions that vary, "
        "and results that are not finite are dropped",
    )


class ActiveLearningScreeningSimulationResult(BaseModel):
    """Result of a simulated active learning screening campaign - used as a mutable object to store intermediate results"""

    campaign_name: str = Field(
        description="Name of the simulated active learning campaign"
    )
    potential_hits: List[str] = Field(
        description="Potential targets (hits) to find in the dataset given the campaign config"
    )
    iteration_metrics_total: List[BootstrappedMetric] = Field(
        default_factory=list,
        description="Total metrics (mae/acc) for each iteration on all data",
    )
    iteration_metrics_suggestions: List[BootstrappedMetric] = Field(
        default_factory=list,
        description="Metrics (mae/acc) for each iteration on suggested data",
    )
    evaluations: List[ActiveLearningEvaluationResult] = Field(
        default_factory=list,
        description="Evaluations of each round, one per target (see "
        "ActiveLearningEvaluationResult.target), in the order they were computed",
    )
    final_model: Optional[BiocentralModelResult] = Field(
        default=None,
        description="The last round's model, in engineering simulations with a model. Its "
        "checkpoints are all the files of the model besides the result",
    )
    iteration_hits: List[List[str]] = Field(
        default_factory=list,
        description="Successful targets (hits) found in each iteration",
    )
    iteration_consecutive_failures: List[int] = Field(
        default_factory=list,
        description="Number of consecutive failures since the last successful target was found",
    )
    stop_reasons: Optional[List[str]] = Field(
        default=None,
        description="Reason(s) for stopping the simulation (stopping criteria reached)",
    )
    # iteration_results is kept empty and only filled by the api to decrease amount of data sent
    iteration_results: List[ActiveLearningIterationResult] = Field(
        default_factory=list,
        description="List of active learning iteration results",
    )
