"""Metrics for evaluating the model of a simulated campaign round on a set of variants.

The metrics and their bootstrapping are biotrainer's. Which metrics, cut-offs and iteration
counts to report, and when to leave one out, is how simulations report results, so it stays
here.
"""

import math
from typing import Callable, Optional, Sequence, Union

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
# NDCG cut-offs: absolute numbers of variants, and percentages of the evaluated set
NDCG_TOP_K = (10, 96)
NDCG_TOP_PERCENT = (1, 10)
MIN_SAMPLES_SPEARMAN = 3

MetricFunction = Callable[[torch.Tensor, torch.Tensor], torch.Tensor]


def _ndcg(top: int, quantile: bool) -> MetricFunction:
    def compute(predicted: torch.Tensor, labels: torch.Tensor) -> torch.Tensor:
        metric = NDCG(quantile=quantile, top=top)
        metric.update(predicted, labels)
        return metric.compute()

    return compute


def _higher_is_better(metric: MetricFunction, higher_is_better: bool) -> MetricFunction:
    """Rank by the lowest values instead if lower is better."""
    if higher_is_better:
        return metric
    return lambda predicted, labels: metric(-predicted, -labels)


def build_metrics_calculator(
    n_samples: int, ranking: bool, higher_is_better: bool
) -> SimpleCustomMetricsCalculator:
    """Calculator for the metrics that are defined for a set of n_samples variants.

    Args:
        n_samples: Size of the evaluated set.
        ranking: Whether to include Spearman and NDCG besides MAE and RMSE.
        higher_is_better: Whether higher labels are better, i.e. maximizing.

    Notes:
        Undefined metrics are left out rather than reported as zero: absolute NDCG
        cut-offs need at least that many variants, percentage cut-offs at least one
        variant in the cut-off, and Spearman at least MIN_SAMPLES_SPEARMAN variants.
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
        for top in NDCG_TOP_K:
            if n_samples >= top:
                metric_functions[f"ndcg_{top}"] = _higher_is_better(
                    _ndcg(top, quantile=False), higher_is_better
                )
        for percent in NDCG_TOP_PERCENT:
            if n_samples * percent // 100 >= 1:
                metric_functions[f"ndcg_{percent}pct"] = _higher_is_better(
                    _ndcg(percent, quantile=True), higher_is_better
                )
    return SimpleCustomMetricsCalculator(torch.device("cpu"), metric_functions)


def _all_metric_names(ranking: bool) -> list[str]:
    """Names of the metrics the suite computes for a set large enough for all of them."""
    n_samples = max(max(NDCG_TOP_K), 100 // min(NDCG_TOP_PERCENT))
    return list(
        build_metrics_calculator(n_samples, ranking, True).metric_functions_dict
    )


def _varies(values: torch.Tensor) -> bool:
    return bool(values.max() > values.min())


def _is_finite(metric: BootstrappedMetric) -> bool:
    """NaN does not survive a JSON round trip, so undefined bootstrap results are dropped."""
    return all(
        math.isfinite(value) for value in (metric.mean, metric.lower, metric.upper)
    )


def evaluate(
    target: str,
    iteration: int,
    predictions: Union[Sequence[float], np.ndarray, torch.Tensor],
    labels: Union[Sequence[float], np.ndarray, torch.Tensor],
    ranking: bool,
    higher_is_better: bool = True,
) -> Optional[ActiveLearningEvaluationResult]:
    """Bootstrapped metrics of predictions against labels, None for an empty set."""
    predicted = torch.as_tensor(np.asarray(predictions), dtype=torch.float32)
    actual = torch.as_tensor(np.asarray(labels), dtype=torch.float32)
    n_samples = len(predicted)
    if n_samples == 0:
        return None

    asked_for = _all_metric_names(ranking)
    # Rankings are meaningless, but would be reported as 0, if nothing varies
    ranking = ranking and _varies(predicted) and _varies(actual)

    indices = list(range(n_samples))
    metrics = Bootstrapper._do_bootstrapping(
        iterations=BOOTSTRAP_ITERATIONS[target],
        sample_size=-1,
        confidence_level=CONFIDENCE_LEVEL,
        seq_ids=indices,
        all_predictions_dict=dict(zip(indices, predicted.unbind())),
        all_targets_dict=dict(zip(indices, actual.unbind())),
        metrics_calculator=build_metrics_calculator(
            n_samples, ranking, higher_is_better
        ),
    )
    metrics = [metric for metric in metrics if _is_finite(metric)]
    computed = {metric.name for metric in metrics}
    return ActiveLearningEvaluationResult(
        target=target,
        iteration=iteration,
        n_evaluated=n_samples,
        metrics=metrics,
        omitted=[name for name in asked_for if name not in computed],
    )
