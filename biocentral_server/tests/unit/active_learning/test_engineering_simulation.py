"""Unit tests for the engineering simulation driver.

The iteration itself is stubbed, so these cover the simulation's own job: drawing
candidates from the landscape, translating variant descriptors back to landscape ids,
revealing labels and honouring the budget.
"""

import random

import pytest
from pydantic import ValidationError
from biotrainer_core.data_classes import Mutation, SequenceData

from biocentral_server.active_learning.al_config import (
    ActiveLearningEngineeringCampaignConfig,
    ActiveLearningEngineeringSimulationConfig,
    ActiveLearningModelType,
    ActiveLearningOptimizationMode,
    ActiveLearningStoppingConfig,
)
from biocentral_server.active_learning.al_simulation_task import (
    ActiveLearningEngineeringSimulationTask,
)
from biocentral_server.active_learning.pipelines.protein_engineering.steps.mutation_generation_step import (
    MutationGenerationStep,
)
from biocentral_server.server_management import (
    ActiveLearningIterationResult,
    ActiveLearningResult,
)

WILDTYPE = "SEQV"


def _landscape():
    """Wildtype plus every single substitution to W, labelled by position."""
    pool = [SequenceData(seq_id="WT", seq=WILDTYPE, label="0.0")]
    for position, residue in enumerate(WILDTYPE):
        if residue == "W":
            continue
        variant = WILDTYPE[:position] + "W" + WILDTYPE[position + 1 :]
        pool.append(
            SequenceData(
                seq_id=f"{residue}{position + 1}W", seq=variant, label=str(position + 1)
            )
        )
    return pool


def _campaign(**overrides):
    return ActiveLearningEngineeringCampaignConfig(
        **{
            "name": "sim",
            "model_type": ActiveLearningModelType.RANDOM,
            "optimization_mode": ActiveLearningOptimizationMode.MAXIMIZE,
            "embedder_name": "one_hot_encoding",
            "wildtype_sequence": WILDTYPE,
            **overrides,
        }
    )


def _substitutions(*descriptors):
    return [Mutation.parse(descriptor) for descriptor in descriptors]


def _simulation(**overrides):
    return ActiveLearningEngineeringSimulationConfig(
        **{
            "simulation_data": _landscape(),
            "start_ids": ["WT", "S1W"],
            "n_suggestions_per_iteration": 1,
            "n_candidates_per_iteration": 3,
            "stopping_config": ActiveLearningStoppingConfig(max_labels_budget=2),
            **overrides,
        }
    )


def _task(campaign=None, simulation=None):
    return ActiveLearningEngineeringSimulationTask(
        al_campaign_config=campaign or _campaign(),
        al_simulation_config=simulation or _simulation(),
    )


class TestConfig:
    def test_duplicate_sequences_are_rejected(self):
        duplicated = _landscape() + [
            SequenceData(seq_id="copy", seq=WILDTYPE, label="1.0")
        ]
        with pytest.raises(ValidationError, match="duplicate sequences"):
            _simulation(simulation_data=duplicated)

    def test_candidates_must_cover_suggestions(self):
        with pytest.raises(ValidationError, match="n_candidates_per_iteration"):
            _simulation(n_candidates_per_iteration=1, n_suggestions_per_iteration=2)

    def test_engineering_simulation_has_no_target_delta(self):
        assert (
            "hit_target_delta"
            not in ActiveLearningEngineeringSimulationConfig.model_fields
        )

    def test_allowed_substitutions_are_checked_against_the_wildtype(self):
        # A position convention mismatch is the failure worth catching here: left alone
        # it reads as a generator that simply never proposes anything scoreable
        with pytest.raises(ValidationError, match="disagrees with the wildtype"):
            _campaign(allowed_substitutions=_substitutions("W1V"))

    def test_allowed_substitutions_must_lie_inside_the_wildtype(self):
        with pytest.raises(ValidationError, match="outside the wildtype"):
            _campaign(allowed_substitutions=_substitutions("S9V"))

    def test_allowed_substitutions_matching_the_wildtype_are_accepted(self):
        substitutions = _substitutions("S1V", "E2W")
        assert _campaign(allowed_substitutions=substitutions).allowed_substitutions == (
            substitutions
        )

    def test_substitutions_at_same_position_are_accepted(self):
        substitutions = _substitutions("S1V", "S1W", "E2A")
        assert _campaign(allowed_substitutions=substitutions).allowed_substitutions == (
            substitutions
        )

    def test_allowed_substitutions_validate_from_json(self):
        campaign = _campaign(
            allowed_substitutions=[{"wt": "S", "position": 1, "mt": "V"}]
        )
        assert campaign.allowed_substitutions == _substitutions("S1V")


class TestBaseSequences:
    def test_the_wildtype_and_everything_measured_are_bases(self):
        task = _task()
        measured = [
            SequenceData(seq_id="S1W", seq="WEQV", label="1"),
            SequenceData(seq_id="E2W", seq="SWQV", label="2"),
        ]
        assert task._base_sequences(measured) == [WILDTYPE, "WEQV", "SWQV"]

    def test_the_wildtype_is_a_base_even_when_the_landscape_omits_it(self):
        # NucB has no wildtype row; without this the generator could only ever propose
        # substitutions at positions it had already measured
        task = _task()
        measured = [SequenceData(seq_id="S1W", seq="WEQV", label="1")]
        assert task._base_sequences(measured)[0] == WILDTYPE

    def test_a_measured_wildtype_is_not_duplicated(self):
        task = _task()
        measured = [SequenceData(seq_id="WT", seq=WILDTYPE, label="0")]
        assert task._base_sequences(measured) == [WILDTYPE]


class TestOracle:
    def test_descriptor_maps_back_to_landscape_id(self):
        task = _task()
        assert task._seq_id("E2W") == "E2W"
        assert task._seq_id("S1W") == "S1W"

    def test_variant_outside_the_landscape_is_named(self):
        task = _task()
        # Valid descriptor against the wildtype, but no such landscape member
        with pytest.raises(ValueError, match="S1C"):
            task._seq_id("S1C")

    def test_descriptor_disagreeing_with_the_wildtype_raises(self):
        task = _task()
        with pytest.raises(ValueError):
            task._seq_id("W1V")

    def test_canonicalisation_rewrites_results_and_suggestions(self):
        task = _task()
        recorded = []
        raw = ActiveLearningIterationResult(
            iteration=1,
            results=[
                ActiveLearningResult(
                    entity_id="E2W", prediction="1.0", uncertainty=0.1, score=0.5
                )
            ],
            suggestions=["E2W"],
        )
        canonical = task._canonicalize_iteration_result(raw, recorded.append)

        assert canonical.suggestions == ["E2W"]
        assert [r.entity_id for r in canonical.results] == ["E2W"]
        # The client rebuilds iteration_results from these updates
        assert recorded and recorded[-1].al_iteration_result is canonical


class TestCandidateSampling:
    def test_sample_excludes_and_respects_budget(self):
        pool = ["AAA", "BBB", "CCC", "DDD"]
        sampled = MutationGenerationStep._sample_candidates(
            pool, {"BBB"}, 2, random.Random(0)
        )
        assert len(sampled) == 2
        assert "BBB" not in sampled
        assert set(sampled) <= set(pool)

    def test_sample_returns_what_it_can_when_the_pool_runs_out(self):
        pool = ["AAA", "BBB"]
        sampled = MutationGenerationStep._sample_candidates(
            pool, {"AAA"}, 5, random.Random(0)
        )
        assert sampled == ["BBB"]

    def test_sampling_is_deterministic_for_a_given_stream(self):
        pool = [f"SEQ{i}" for i in range(20)]
        first = MutationGenerationStep._sample_candidates(
            pool, set(), 5, random.Random(7)
        )
        second = MutationGenerationStep._sample_candidates(
            pool, set(), 5, random.Random(7)
        )
        assert first == second

    # A large pool is drawn from by rejection, a scarce one filtered first
    @pytest.mark.parametrize("n_excluded", [100, 950])
    def test_sample_is_distinct_unexcluded_and_seeded(self, n_excluded):
        pool = [f"SEQ{i}" for i in range(1000)]
        excluded = set(pool[:n_excluded])

        def sample(seed):
            return MutationGenerationStep._sample_candidates(
                pool, excluded, 40, random.Random(seed)
            )

        sampled = sample(0)
        assert len(sampled) == 40
        assert len(set(sampled)) == 40
        assert set(sampled) <= set(pool) - excluded
        assert sample(0) == sampled
        assert sample(1) != sampled

    def test_a_scarce_pool_returns_every_unexcluded_member(self):
        pool = [f"SEQ{i}" for i in range(100)]
        sampled = MutationGenerationStep._sample_candidates(
            pool, set(pool[:95]), 10, random.Random(0)
        )
        assert sorted(sampled) == sorted(pool[95:])

    def test_a_pool_of_duplicates_stops_drawing(self, monkeypatch):
        monkeypatch.setattr(
            "biocentral_server.active_learning.pipelines.protein_engineering.steps"
            ".mutation_generation_step.MAX_DRAWS",
            50,
        )
        # Rejection sees 100 members but only one is distinct, so it cannot fill 10
        sampled = MutationGenerationStep._sample_candidates(
            ["AAA"] * 100, set(), 10, random.Random(0)
        )
        assert sampled == ["AAA"]

    def test_a_large_pool_is_not_permuted(self):
        class RecordingRandom(random.Random):
            def __init__(self, seed):
                super().__init__(seed)
                self.sample_sizes = []

            def sample(self, population, k, **kwargs):
                self.sample_sizes.append(k)
                return super().sample(population, k, **kwargs)

        pool = [f"SEQ{i}" for i in range(100_000)]
        rng = RecordingRandom(0)
        MutationGenerationStep._sample_candidates(pool, set(pool[:100]), 1000, rng)
        # Permuting the pool would sample all of it, to keep a small part
        assert all(size <= 1000 for size in rng.sample_sizes)


class TestRoundLoop:
    def _run(self, task, suggestions_per_round):
        """Drive the loop with stubbed iterations, recording what each round was given."""
        seen = []

        def fake_iteration(
            iteration_number,
            n_to_suggest,
            coefficient,
            current_training_data,
            update_dto_callback,
        ):
            labelled = [d for d in current_training_data if d.get_set() == "train"]
            seen.append(
                {
                    "iteration": iteration_number,
                    "n_to_suggest": n_to_suggest,
                    "n_labelled": len(labelled),
                }
            )
            suggested = suggestions_per_round[iteration_number - 1]
            return ActiveLearningIterationResult(
                iteration=iteration_number,
                results=[
                    ActiveLearningResult(
                        entity_id=s, prediction="1.0", uncertainty=0.1, score=0.5
                    )
                    for s in suggested
                ],
                suggestions=list(suggested),
            )

        task._run_single_iteration = fake_iteration
        dto = task._run_simulation(lambda _dto: None)
        return seen, dto

    def test_budget_clamps_the_final_round(self):
        task = _task(
            simulation=_simulation(
                n_suggestions_per_iteration=2,
                n_candidates_per_iteration=3,
                stopping_config=ActiveLearningStoppingConfig(max_labels_budget=3),
            )
        )
        seen, dto = self._run(task, [["E2W", "Q3W"], ["V4W"]])
        assert [round_["n_to_suggest"] for round_ in seen] == [2, 1]
        assert dto.al_simulation_result.stop_reasons

    def test_suggestions_become_labelled_training_data(self):
        task = _task()
        seen, _ = self._run(task, [["E2W"], ["Q3W"]])
        # Two start ids, then one revealed per round
        assert [round_["n_labelled"] for round_ in seen][:2] == [2, 3]

    def test_hits_are_counted_against_landscape_labels(self):
        task = _task()
        _, dto = self._run(task, [["V4W"], ["Q3W"]])
        result = dto.al_simulation_result
        assert result.iteration_hits
        # Hits are reported as landscape ids, not descriptors
        for hits in result.iteration_hits:
            assert all(h in {d.seq_id for d in _landscape()} for h in hits)

    def test_candidates_and_picked_are_evaluated_each_round(self):
        task = _task()
        self._run(task, [["E2W"], ["Q3W"]])
        evaluations = task.al_simulation_result.evaluations
        assert [(e.target, e.iteration) for e in evaluations] == [
            ("candidates", 1),
            ("picked", 1),
            ("candidates", 2),
            ("picked", 2),
        ]
        assert all(e.n_evaluated == 1 for e in evaluations)
        assert all({m.name for m in e.metrics} == {"mae", "rmse"} for e in evaluations)

        # The stub predicts 1.0 everywhere, and E2W / Q3W are labelled 2 / 3
        picked = {e.iteration: e for e in evaluations if e.target == "picked"}
        errors = {
            iteration: {m.name: m.mean for m in e.metrics}
            for iteration, e in picked.items()
        }
        assert errors[1]["mae"] == pytest.approx(1.0)
        assert errors[2]["rmse"] == pytest.approx(2.0)
