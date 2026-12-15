"""Unit tests for the engineering candidate generator.

The generator has to stay inside a landscape's design space, mutate every base it is
given rather than only the first, and -- in a simulation -- never propose a variant the
landscape has no label for. The golden values below were recorded from the generator
before the mutation generation strategies replaced it, to keep seeded results comparable.
"""

import json
import os
import random
import subprocess
import sys
import types

import pytest
from biotrainer_core.data_classes import Mutation, SequenceData
from biotrainer_core.utils.constants import STANDARD_AAS
from pydantic import ValidationError

from biocentral_server.active_learning import mutation_generation_strategies
from biocentral_server.active_learning.al_config import ActiveLearningOptimizationMode
from biocentral_server.active_learning.mutation_generation_strategies import (
    DrawFromPool,
    FixedDepth,
    MutateBaseSequences,
    MutateBestMeasured,
    PoissonDepth,
    UniformDepth,
    _design_space,
    _num_reachable_sequences,
)
from biocentral_server.active_learning.pipelines.protein_engineering.steps.mutation_generation_step import (
    MutationGenerationStep,
)

WILDTYPE = "ACDEFG"
# Position 1 may hold A or M, position 3 may hold D, K or W. Three single substitutions
# and two doubles are reachable from the wildtype, which is small enough to enumerate.
ALLOWED = [Mutation.parse(descriptor) for descriptor in ("A1M", "D3K", "D3W")]
SINGLES = {"MCDEFG", "ACKEFG", "ACWEFG"}
DOUBLES = {"MCKEFG", "MCWEFG"}


def _generate(
    bases,
    depth=None,
    excluded=frozenset(),
    pool=None,
    n=100,
    seed=0,
    wildtype=WILDTYPE,
    allowed=ALLOWED,
):
    context = types.SimpleNamespace(
        base_sequences=list(bases),
        wildtype_sequence=wildtype,
        allowed_substitutions=allowed,
        candidate_pool=pool,
        n_mutations=n,
        iteration=1,
    )
    strategy = MutateBaseSequences(substitution_depth=depth or FixedDepth())
    return strategy.generate(context, set(excluded), random.Random(seed))


class TestDesignSpace:
    def test_alphabet_includes_the_wildtype_residue(self):
        # Reverting to the wildtype is part of a design space, so it must be drawable
        assert _design_space(WILDTYPE, ALLOWED) == {
            0: ["A", "M"],
            2: ["D", "K", "W"],
        }

    def test_without_a_design_space_every_position_takes_any_residue(self):
        space = _design_space("AC", None)
        assert space == {0: sorted(STANDARD_AAS), 1: sorted(STANDARD_AAS)}

    def test_num_reachable_sequences_sums_over_position_subsets(self):
        # Alternatives [1, 2]: three singles, and one double of 1 * 2
        assert _num_reachable_sequences([1, 2], [1]) == 3
        assert _num_reachable_sequences([1, 2], [2]) == 2
        assert _num_reachable_sequences([1, 2], [1, 2]) == 5


class TestGeneration:
    def test_candidates_stay_inside_the_design_space(self):
        assert set(_generate([WILDTYPE])) == SINGLES

    def test_candidates_differ_from_their_base_at_exactly_the_depth(self):
        for candidate in _generate([WILDTYPE], depth=FixedDepth(depth=2)):
            differing = sum(a != b for a, b in zip(WILDTYPE, candidate))
            assert differing == 2
        assert set(_generate([WILDTYPE], depth=FixedDepth(depth=2))) == DOUBLES

    def test_a_mix_of_depths_draws_from_each(self):
        assert (
            set(_generate([WILDTYPE], depth=UniformDepth(min_depth=1, max_depth=2)))
            == SINGLES | DOUBLES
        )

    def test_every_base_is_mutated_not_just_the_first(self):
        # MCKEFG is only one substitution away from the second base
        candidates = set(_generate([WILDTYPE, "MCDEFG"], n=6))
        assert "MCKEFG" in candidates
        assert candidates == SINGLES | {"ACDEFG", "MCKEFG", "MCWEFG"}

    def test_a_pool_restricts_candidates_to_sequences_it_holds(self):
        candidates = _generate([WILDTYPE], pool={"ACKEFG"})
        assert candidates == ["ACKEFG"]

    def test_excluded_sequences_never_come_back(self):
        assert set(_generate([WILDTYPE], excluded={"ACKEFG"})) == SINGLES - {"ACKEFG"}

    def test_target_is_capped_by_what_the_design_space_admits(self):
        # Asking for 100 from a space holding 3 collects the 3 instead of drawing on
        assert len(_generate([WILDTYPE], n=100)) == 3

    def test_more_substitutions_than_positions_yields_nothing(self):
        assert _generate([WILDTYPE], depth=FixedDepth(depth=3)) == []

    def test_drawing_stops_at_the_work_bound(self, monkeypatch):
        monkeypatch.setattr(mutation_generation_strategies, "MAX_DRAWS", 50)
        # Nothing is reachable, so only the work bound can end the loop
        assert _generate([WILDTYPE], pool=set()) == []


class TestExecute:
    def _context(self, iteration, **overrides):
        context = types.SimpleNamespace(
            al_training_data=[],
            wildtype_sequence=WILDTYPE,
            base_sequences=[WILDTYPE],
            candidate_pool=None,
            mutation_generation_strategy=MutateBaseSequences(),
            al_optimization_mode=ActiveLearningOptimizationMode.MAXIMIZE,
            allowed_substitutions=None,
            n_mutations=5,
            n_suggestions=1,
            iteration=iteration,
            mutations=None,
        )
        for key, value in overrides.items():
            setattr(context, key, value)
        return context

    def _run(self, iteration, campaign_seed=42, **overrides):
        # The iteration task reseeds the global stream per round before the pipeline runs
        random.seed(campaign_seed)
        context = self._context(iteration, **overrides)
        return MutationGenerationStep()._execute(context).mutations

    def test_the_same_round_reproduces_under_the_same_campaign_seed(self):
        assert self._run(1) == self._run(1)

    def test_consecutive_rounds_draw_different_candidates(self):
        # The campaign seed is identical each round, so only the iteration can differ them
        assert self._run(1) != self._run(2)

    def test_the_wildtype_is_never_proposed_as_its_own_variant(self):
        candidates = self._run(1, allowed_substitutions=ALLOWED, n_mutations=100)
        assert WILDTYPE not in candidates

    def test_drawing_from_a_pool_samples_rather_than_generates(self):
        candidates = self._run(
            1,
            mutation_generation_strategy=DrawFromPool(),
            candidate_pool=["ACKEFG", "ACWEFG"],
            n_mutations=2,
        )
        assert sorted(candidates) == ["ACKEFG", "ACWEFG"]


GENERATE = (
    "import json, random, types\n"
    "from biocentral_server.active_learning.mutation_generation_strategies import "
    "MutateBaseSequences\n"
    "wildtype = 'MKTAYIAKQRQISFVKSHFSRQ'\n"
    "context = types.SimpleNamespace(base_sequences=[wildtype], wildtype_sequence=wildtype,"
    "allowed_substitutions=None, candidate_pool=None, n_mutations=50, iteration=1)\n"
    "print(json.dumps(MutateBaseSequences().generate(context, set(), random.Random(42))))"
)


def _generate_in_process_with_hash_seed(hash_seed: str) -> list:
    """Each RQ work horse has its own string hash seed; mimic that per subprocess."""
    completed = subprocess.run(
        [sys.executable, "-c", GENERATE],
        env={**os.environ, "PYTHONHASHSEED": hash_seed},
        capture_output=True,
        text=True,
        check=True,
    )
    return json.loads(completed.stdout.strip().splitlines()[-1])


def test_order_does_not_depend_on_the_process_hash_seed():
    first = _generate_in_process_with_hash_seed("1")
    second = _generate_in_process_with_hash_seed("2")

    assert len(first) == 50
    assert first == second


LONG_WILDTYPE = "MKTAYIAKQRQISFVKSHFSRQ"


def test_a_fixed_depth_replays_the_draws_of_the_generator_it_replaced():
    bases = [LONG_WILDTYPE, "MKTAYIAKQRQISFVKSHFSRA"]

    def draw(depth):
        return _generate(
            bases,
            FixedDepth(depth=depth),
            excluded={LONG_WILDTYPE},
            n=6,
            seed=7,
            wildtype=LONG_WILDTYPE,
            allowed=None,
        )

    assert draw(1) == [
        "MKTAPIAKQRQISFVKSHFSRA",
        "MKWAYIAKQRQISFVKSHFSRQ",
        "MKTAYIAKQRQYSFVKSHFSRQ",
        "MKTAYIAKQRQISFVKHHFSRQ",
        "MKQAYIAKQRQISFVKSHFSRQ",
        "MKIAYIAKQRQISFVKSHFSRA",
    ]
    assert draw(2) == [
        "MKTACIAKQRQIDFVKSHFSRA",
        "MKTAYIAKQRQCSFVKSHVSRQ",
        "MRQAYIAKQRQISFVKSHFSRQ",
        "MKQAYIAWQRQISFVKSHFSRQ",
        "MKTYYIAKQRQISFVKSHKSRQ",
        "MKTAYIAKQRQIIFVKSHCSRQ",
    ]
    pool = [
        LONG_WILDTYPE[:i] + a + LONG_WILDTYPE[i + 1 :] for i in range(6) for a in "AC"
    ]
    context = types.SimpleNamespace(candidate_pool=pool, n_mutations=5)
    assert DrawFromPool().generate(context, {pool[0]}, random.Random(7)) == [
        "MKCAYIAKQRQISFVKSHFSRQ",
        "MATAYIAKQRQISFVKSHFSRQ",
        "MKTAYIAKQRQISFVKSHFSRQ",
        "MKTAYAAKQRQISFVKSHFSRQ",
        "CKTAYIAKQRQISFVKSHFSRQ",
    ]


class TestSubstitutionDepth:
    def test_depth_distributions_come_from_scipy(self):
        assert FixedDepth(depth=3).weights() == {3: 1.0}
        assert UniformDepth(min_depth=2, max_depth=4).weights() == pytest.approx(
            {2: 1 / 3, 3: 1 / 3, 4: 1 / 3}
        )
        weights = PoissonDepth(mean=2.0, max_depth=3).weights()
        assert weights[2] == pytest.approx(weights[1])  # Poisson(2): P(1) == P(2)
        assert weights[3] == pytest.approx(weights[2] * 2 / 3)

    def test_uniform_depths_must_not_run_backwards(self):
        with pytest.raises(ValidationError, match="max_depth"):
            UniformDepth(min_depth=3, max_depth=2)


class TestMutateBestMeasured:
    def _context(self, mode=ActiveLearningOptimizationMode.MAXIMIZE):
        labels = {"AAAA": "1", "CCCC": "3", "DDDD": "2", "EEEE": "3"}
        return types.SimpleNamespace(
            al_optimization_mode=mode,
            al_training_data=[
                SequenceData(seq_id=seq, seq=seq, label=label)
                for seq, label in labels.items()
            ],
        )

    def test_the_best_k_are_ranked_by_label_with_ties_in_training_order(self):
        strategy = MutateBestMeasured(top_k=3)
        assert strategy.base_sequences(self._context()) == ["CCCC", "EEEE", "DDDD"]

    def test_minimizing_ranks_the_lowest_labels_first(self):
        strategy = MutateBestMeasured(top_k=2)
        context = self._context(ActiveLearningOptimizationMode.MINIMIZE)
        assert strategy.base_sequences(context) == ["AAAA", "DDDD"]

    def test_all_measured_variants_are_used_without_a_top_k(self):
        assert len(MutateBestMeasured().base_sequences(self._context())) == 4
