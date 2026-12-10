"""Unit tests for the evaluation metric suite used by simulated campaigns."""

import numpy as np
import pytest
import torch

from biocentral_server.active_learning.evaluation import (
    build_metrics_calculator,
    evaluate,
)
from biotrainer.shared import NDCG


def _biotrainer_ndcg(predictions, labels, k):
    metric = NDCG(quantile=False, top=k)
    metric.update(
        torch.tensor(predictions, dtype=torch.float32),
        torch.tensor(labels, dtype=torch.float32),
    )
    return metric.compute().item()


def _suite(n_samples, ranking=True, higher_is_better=True):
    return build_metrics_calculator(n_samples, ranking, higher_is_better)


def _compute(calculator, predictions, labels):
    return calculator.compute_metrics(
        torch.tensor(predictions, dtype=torch.float32),
        torch.tensor(labels, dtype=torch.float32),
    )


class TestMetricsCalculator:
    def test_perfect_predictions(self):
        labels = np.arange(1.0, 21.0)
        result = _compute(_suite(20), labels, labels)
        assert result["mae"] == pytest.approx(0)
        assert result["rmse"] == pytest.approx(0)
        assert result["spearman"] == pytest.approx(1)
        assert result["ndcg_10"] == pytest.approx(1)

    def test_reversed_predictions_have_negative_spearman(self):
        labels = np.arange(1.0, 21.0)
        assert _compute(_suite(20), -labels, labels)["spearman"] == pytest.approx(-1)

    def test_constant_error(self):
        labels = np.arange(1.0, 21.0)
        result = _compute(_suite(20), labels + 2, labels)
        assert result["mae"] == pytest.approx(2)
        assert result["rmse"] == pytest.approx(2)

    def test_ndcg_cut_offs_map_to_biotrainers_absolute_cut_offs(self):
        rng = np.random.default_rng(0)
        labels = rng.normal(size=200)
        predictions = labels + rng.normal(size=200)
        result = _compute(_suite(200), predictions, labels)
        # Percentages of the evaluated set: 1% of 200 is 2, 10% is 20
        for name, k in (
            ("ndcg_10", 10),
            ("ndcg_96", 96),
            ("ndcg_1pct", 2),
            ("ndcg_10pct", 20),
        ):
            assert result[name] == pytest.approx(
                _biotrainer_ndcg(predictions, labels, k), abs=1e-5
            ), name

    def test_minimizing_ranks_by_the_lowest_values(self):
        labels = np.arange(1.0, 21.0)
        # Orders the 10 highest labels perfectly but scrambles the 10 lowest
        predictions = np.where(labels > 10, labels, 11 - labels)
        maximized = _compute(_suite(20), predictions, labels)["ndcg_10"]
        minimized = _compute(_suite(20, higher_is_better=False), predictions, labels)[
            "ndcg_10"
        ]
        assert maximized == pytest.approx(1)
        assert minimized < 0.99

    @pytest.mark.parametrize(
        ("n_samples", "expected"),
        [
            (1, {"mae", "rmse"}),
            (2, {"mae", "rmse"}),
            (3, {"mae", "rmse", "spearman"}),
            (9, {"mae", "rmse", "spearman"}),
            (10, {"mae", "rmse", "spearman", "ndcg_10", "ndcg_10pct"}),
            (
                96,
                {"mae", "rmse", "spearman", "ndcg_10", "ndcg_96", "ndcg_10pct"},
            ),
            (
                100,
                {
                    "mae",
                    "rmse",
                    "spearman",
                    "ndcg_10",
                    "ndcg_96",
                    "ndcg_1pct",
                    "ndcg_10pct",
                },
            ),
        ],
    )
    def test_undefined_metrics_are_left_out(self, n_samples, expected):
        calculator = _suite(n_samples)
        assert set(calculator.metric_functions_dict) == expected


class TestEvaluate:
    def test_reports_target_iteration_and_size(self):
        labels = np.arange(1.0, 21.0)
        result = evaluate(
            target="validation",
            iteration=3,
            predictions=labels + 2,
            labels=labels,
            ranking=True,
            higher_is_better=True,
        )
        assert (result.target, result.iteration, result.n_evaluated) == (
            "validation",
            3,
            20,
        )

    def test_metrics_are_bootstrapped(self):
        labels = np.arange(1.0, 21.0)
        result = evaluate("validation", 1, labels + 2, labels, True, True)
        metrics = {metric.name: metric for metric in result.metrics}
        assert set(metrics) == {"mae", "rmse", "spearman", "ndcg_10", "ndcg_10pct"}
        assert metrics["mae"].mean == pytest.approx(2)
        assert metrics["mae"].iterations == 1000
        assert metrics["spearman"].lower <= metrics["spearman"].mean
        assert metrics["spearman"].mean <= metrics["spearman"].upper

    def test_empty_set_is_skipped(self):
        assert evaluate("validation", 1, np.array([]), np.array([]), True, True) is None

    def test_rankings_are_skipped_when_labels_do_not_vary(self):
        # torchmetrics would report a correlation of 0 for constant labels
        labels = np.full(20, 3.0)
        result = evaluate("validation", 1, labels + np.arange(20.0), labels, True, True)
        assert {metric.name for metric in result.metrics} == {"mae", "rmse"}

    def test_non_finite_metrics_are_dropped(self):
        # NaN does not survive the JSON round trip of the result
        labels = np.arange(1.0, 21.0)
        predictions = labels.copy()
        predictions[0] = np.nan
        result = evaluate("validation", 1, predictions, labels, True, True)
        assert result.metrics == []

    def test_omitted_lists_the_metrics_a_set_is_too_small_for(self):
        labels = np.arange(1.0, 6.0)
        result = evaluate("validation", 1, labels + 1, labels, True, True)
        assert result.omitted == ["ndcg_10", "ndcg_96", "ndcg_1pct", "ndcg_10pct"]

    def test_nothing_is_omitted_when_every_metric_is_defined(self):
        labels = np.arange(1.0, 201.0)
        assert evaluate("validation", 1, labels + 1, labels, True, True).omitted == []

    def test_omitted_lists_the_rankings_skipped_for_constant_labels(self):
        labels = np.full(200, 3.0)
        result = evaluate(
            "validation", 1, labels + np.arange(200.0), labels, True, True
        )
        assert result.omitted == [
            "spearman",
            "ndcg_10",
            "ndcg_96",
            "ndcg_1pct",
            "ndcg_10pct",
        ]

    def test_rankings_that_were_not_requested_are_not_omitted(self):
        labels = np.arange(1.0, 201.0)
        assert evaluate("candidates", 1, labels + 1, labels, False, True).omitted == []

    def test_omitted_includes_metrics_dropped_for_not_being_finite(self):
        labels = np.arange(1.0, 21.0)
        predictions = labels.copy()
        predictions[0] = np.nan
        result = evaluate("validation", 1, predictions, labels, True, True)
        assert result.omitted == [
            "mae",
            "rmse",
            "spearman",
            "ndcg_10",
            "ndcg_96",
            "ndcg_1pct",
            "ndcg_10pct",
        ]
