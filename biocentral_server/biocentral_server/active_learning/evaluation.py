"""Metrics for evaluating the model of a simulated campaign round on a set of variants.

The metrics and their bootstrapping are biotrainer's. Which metrics, cut-offs and iteration
counts to report, and when to leave one out, is how simulations report results, so it stays
here.
"""

import math
from typing import Callable, Mapping, Optional, Sequence, Union

import numpy as np
import torch
from biotrainer_core.data_classes import BootstrappedMetric
from torchmetrics.functional import (
    mean_absolute_error,
    mean_squared_error,
    spearman_corrcoef,
)

from biotrainer.shared import NDCG, Bootstrapper, SimpleCustomMetricsCalculator

from ..server_management import ActiveLearningEvaluationResult

# Few resamples leave the bounds of a percentile interval noisy, but the landscape is large
# enough for each resample to be costly
BOOTSTRAP_ITERATIONS = {
    "train": 1000,
    "validation": 1000,
    "candidates": 1000,
    "picked": 1000,
    "landscape": 100,
}
CONFIDENCE_LEVEL = 0.05
# Cut-offs for the best variants: absolute numbers of variants, and percentages of the
# evaluated set
TOP_K = (10, 96)
TOP_PERCENT = (1, 10)
MIN_SAMPLES_SPEARMAN = 3
DISTANCE_GROUPS = (
    (1, 1),
    (2, 2),
    (3, 3),
    (4, 4),
    (5, 5),
    (6, 7),
    (8, 9),
    (10, math.inf),
)

MetricFunction = Callable[[torch.Tensor, torch.Tensor], torch.Tensor]

# Bias is the mean of prediction minus label
STRATUM_METRICS: dict[str, MetricFunction] = {
    "mae": mean_absolute_error,
    "bias": lambda predicted, labels: (predicted - labels).mean(),
}


def _cut_offs(n_samples: int) -> dict[str, int]:
    """Number of variants in each cut-off a set is large enough for, by metric name suffix."""
    cut_offs = {str(top): top for top in TOP_K if n_samples >= top}
    for percent in TOP_PERCENT:
        k = n_samples * percent // 100
        if k >= 1:
            cut_offs[f"{percent}pct"] = k
    return cut_offs


def _ndcg(top: int) -> MetricFunction:
    def compute(predicted: torch.Tensor, labels: torch.Tensor) -> torch.Tensor:
        metric = NDCG(quantile=False, top=top)
        metric.update(predicted, labels)
        return metric.compute()

    return compute


def _best(values: torch.Tensor, k: int, higher_is_better: bool) -> torch.Tensor:
    """Indices of the k best values."""
    return values.topk(k, largest=higher_is_better).indices


def _precision_top(k: int, higher_is_better: bool) -> MetricFunction:
    """Share of the k variants predicted best that are among the k best."""

    def compute(predicted: torch.Tensor, labels: torch.Tensor) -> torch.Tensor:
        best_predicted = _best(predicted, k, higher_is_better)
        return (
            torch.isin(best_predicted, _best(labels, k, higher_is_better))
            .float()
            .mean()
        )

    return compute


def _error_top(
    k: int, higher_is_better: bool, reduce: Callable[[torch.Tensor], torch.Tensor]
) -> MetricFunction:
    """Predictions minus labels on the k best variants, reduced to one number."""

    def compute(predicted: torch.Tensor, labels: torch.Tensor) -> torch.Tensor:
        best = _best(labels, k, higher_is_better)
        return reduce(predicted[best] - labels[best])

    return compute


def _higher_is_better(metric: MetricFunction, higher_is_better: bool) -> MetricFunction:
    """Rank by the lowest values instead if lower is better."""
    if higher_is_better:
        return metric
    return lambda predicted, labels: metric(-predicted, -labels)


def build_metrics_calculator(
    n_samples: int,
    ranking: bool,
    higher_is_better: bool,
    best_variants: bool = False,
) -> SimpleCustomMetricsCalculator:
    """Calculator for the metrics that are defined for a set of n_samples variants.

    Args:
        n_samples: Size of the evaluated set.
        ranking: Whether to include Spearman and NDCG besides MAE and RMSE.
        higher_is_better: Whether higher labels are better, i.e. maximizing.
        best_variants: Whether to include, with the ranking metrics, how many of the best
            variants are found (precision) and how the best variants are predicted (bias
            and MAE, in label units).

    Notes:
        Undefined metrics are left out rather than reported as zero: absolute cut-offs
        need at least that many variants, percentage cut-offs at least one variant in the
        cut-off, and Spearman at least MIN_SAMPLES_SPEARMAN variants.
    """
    metric_functions: dict[str, MetricFunction] = {
        "mae": mean_absolute_error,
        "rmse": lambda predicted, labels: torch.sqrt(
            mean_squared_error(predicted, labels)
        ),
    }
    if ranking:
        if n_samples >= MIN_SAMPLES_SPEARMAN:
            metric_functions["spearman"] = _higher_is_better(
                spearman_corrcoef, higher_is_better
            )
        for name, k in _cut_offs(n_samples).items():
            metric_functions[f"ndcg_{name}"] = _higher_is_better(
                _ndcg(k), higher_is_better
            )
            if best_variants:
                metric_functions[f"precision_top_{name}"] = _precision_top(
                    k, higher_is_better
                )
                metric_functions[f"bias_top_{name}"] = _error_top(
                    k, higher_is_better, torch.mean
                )
                metric_functions[f"mae_top_{name}"] = _error_top(
                    k, higher_is_better, lambda errors: errors.abs().mean()
                )
    return SimpleCustomMetricsCalculator(torch.device("cpu"), metric_functions)


def _all_metric_names(ranking: bool, best_variants: bool = False) -> list[str]:
    """Names of the metrics the suite computes for a set large enough for all of them."""
    n_samples = max(max(TOP_K), 100 // min(TOP_PERCENT))
    return list(
        build_metrics_calculator(
            n_samples, ranking, True, best_variants
        ).metric_functions_dict
    )


def _varies(values: torch.Tensor) -> bool:
    return bool(values.max() > values.min())


def _is_finite(metric: BootstrappedMetric) -> bool:
    """NaN does not survive a JSON round trip, so undefined bootstrap results are dropped."""
    return all(
        math.isfinite(value) for value in (metric.mean, metric.lower, metric.upper)
    )


def _bootstrap(
    iterations: int,
    predicted: torch.Tensor,
    actual: torch.Tensor,
    metrics_calculator: SimpleCustomMetricsCalculator,
) -> list[BootstrappedMetric]:
    """Bootstrapped metrics of the predictions, those that are finite."""
    indices = list(range(len(predicted)))
    metrics = Bootstrapper._do_bootstrapping(
        iterations=iterations,
        sample_size=-1,
        confidence_level=CONFIDENCE_LEVEL,
        seq_ids=indices,
        all_predictions_dict=dict(zip(indices, predicted.unbind())),
        all_targets_dict=dict(zip(indices, actual.unbind())),
        metrics_calculator=metrics_calculator,
    )
    return [metric for metric in metrics if _is_finite(metric)]


def _group_name(first: int, last: float) -> str:
    if math.isinf(last):
        return f"{first}+"
    return str(first) if first == last else f"{first}-{last}"


def _strata(
    iterations: int,
    distance_to: str,
    distances: torch.Tensor,
    predicted: torch.Tensor,
    actual: torch.Tensor,
) -> list[BootstrappedMetric]:
    """Bootstrapped error by group of mutational distance, for the groups with variants."""
    metrics = []
    for first, last in DISTANCE_GROUPS:
        in_group = (distances >= first) & (distances <= last)
        if not in_group.any():
            continue
        group = _group_name(first, last)
        metrics += [
            metric.model_copy(update={"name": f"{metric.name}_{distance_to}_{group}"})
            for metric in _bootstrap(
                iterations,
                predicted[in_group],
                actual[in_group],
                SimpleCustomMetricsCalculator(torch.device("cpu"), STRATUM_METRICS),
            )
        ]
    return metrics


def evaluate(
    target: str,
    iteration: int,
    predictions: Union[Sequence[float], np.ndarray, torch.Tensor],
    labels: Union[Sequence[float], np.ndarray, torch.Tensor],
    ranking: bool,
    higher_is_better: bool = True,
    distances: Optional[Mapping[str, np.ndarray]] = None,
) -> Optional[ActiveLearningEvaluationResult]:
    """Bootstrapped metrics of predictions against labels, None for an empty set.

    The landscape's metrics also cover its best variants.

    Args:
        distances: Mutational distance of each variant, by what it is measured to:
            "nearest_seen" or "wildtype". The error by distance is bootstrapped within
            each range of distances.
    """
    predicted = torch.as_tensor(np.asarray(predictions), dtype=torch.float32)
    actual = torch.as_tensor(np.asarray(labels), dtype=torch.float32)
    n_samples = len(predicted)
    if n_samples == 0:
        return None

    best_variants = target == "landscape"
    asked_for = _all_metric_names(ranking, best_variants)
    # Rankings are meaningless, but would be reported as 0, if nothing varies
    ranking = ranking and _varies(predicted) and _varies(actual)

    iterations = BOOTSTRAP_ITERATIONS[target]
    metrics = _bootstrap(
        iterations,
        predicted,
        actual,
        build_metrics_calculator(n_samples, ranking, higher_is_better, best_variants),
    )
    computed = {metric.name for metric in metrics}
    for distance_to, distance in (distances or {}).items():
        metrics += _strata(
            iterations, distance_to, torch.as_tensor(distance), predicted, actual
        )
    return ActiveLearningEvaluationResult(
        target=target,
        iteration=iteration,
        n_evaluated=n_samples,
        metrics=metrics,
        omitted=[name for name in asked_for if name not in computed],
    )
