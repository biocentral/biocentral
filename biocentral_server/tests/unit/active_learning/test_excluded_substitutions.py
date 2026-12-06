"""Unit tests for excluded_substitutions on engineering campaign configs."""

import pytest
from biotrainer_core.data_classes import Mutation
from biotrainer_core.utils.constants import STANDARD_AAS
from pydantic import ValidationError

from biocentral_server.active_learning.al_config import (
    ActiveLearningEngineeringCampaignConfig,
    ActiveLearningModelType,
    ActiveLearningOptimizationMode,
)

WILDTYPE = "MKT"


def _config(**overrides) -> ActiveLearningEngineeringCampaignConfig:
    return ActiveLearningEngineeringCampaignConfig(
        **{
            "name": "exclusions",
            "model_type": ActiveLearningModelType.RANDOM,
            "optimization_mode": ActiveLearningOptimizationMode.MAXIMIZE,
            "embedder_name": "one_hot_encoding",
            "wildtype_sequence": WILDTYPE,
            **overrides,
        }
    )


def _substitutions(config) -> set:
    return {(mutation.position, mutation.mt) for mutation in config.allowed_substitutions}


def _allowed(position: int, residues: str) -> list:
    wildtype = WILDTYPE[position - 1]
    return [
        Mutation(wt=wildtype, position=position, mt=residue, one_indexed=True)
        for residue in residues
        if residue != wildtype
    ]


def _all_except(excluded: str) -> str:
    return "".join(residue for residue in STANDARD_AAS if residue not in excluded)


class TestConversion:
    def test_without_exclusions_nothing_changes(self):
        assert _config().allowed_substitutions is None

    def test_empty_exclusions_allow_everything(self):
        config = _config(excluded_substitutions={"everywhere": "", "at_positions": {}})
        assert config.allowed_substitutions is None

    def test_residues_excluded_everywhere_are_never_allowed(self):
        config = _config(excluded_substitutions={"everywhere": "CP"})
        substitutions = _substitutions(config)
        assert len(substitutions) == 3 * 17
        assert not any(residue in "CP" for _, residue in substitutions)

    def test_residues_excluded_at_a_position_stay_allowed_elsewhere(self):
        config = _config(excluded_substitutions={"at_positions": {2: "W"}})
        substitutions = _substitutions(config)
        assert (2, "W") not in substitutions
        assert (1, "W") in substitutions and (3, "W") in substitutions

    def test_the_wildtype_residue_is_never_a_substitution(self):
        config = _config(excluded_substitutions={"at_positions": {1: "M"}})
        substitutions = _substitutions(config)
        assert len(substitutions) == 3 * 19
        assert all(WILDTYPE[position - 1] != residue for position, residue in substitutions)

    def test_excluding_every_alternative_freezes_a_position(self):
        config = _config(excluded_substitutions={"at_positions": {2: STANDARD_AAS}})
        assert {position for position, _ in _substitutions(config)} == {1, 3}

    def test_converted_substitutions_are_one_indexed_and_match_the_wildtype(self):
        config = _config(excluded_substitutions={"everywhere": "C"})
        for mutation in config.allowed_substitutions:
            assert mutation.one_indexed
            assert WILDTYPE[mutation.get_pos()] == mutation.wt


class TestValidation:
    def test_excluding_everything_is_rejected(self):
        with pytest.raises(ValidationError, match="exclude every substitution"):
            _config(excluded_substitutions={"everywhere": STANDARD_AAS})

    def test_positions_outside_the_wildtype_are_rejected(self):
        with pytest.raises(ValidationError, match="outside the wildtype"):
            _config(excluded_substitutions={"at_positions": {4: "W"}})

    def test_zero_is_not_a_one_indexed_position(self):
        with pytest.raises(ValidationError, match="one-indexed"):
            _config(excluded_substitutions={"at_positions": {0: "W"}})

    @pytest.mark.parametrize(
        "exclusions",
        [{"everywhere": "X"}, {"everywhere": "c"}, {"at_positions": {1: "B"}}],
    )
    def test_non_standard_residues_are_rejected(self, exclusions):
        with pytest.raises(ValidationError, match="standard amino acids"):
            _config(excluded_substitutions=exclusions)


class TestBothLists:
    def test_matching_lists_are_accepted(self):
        allowed = _allowed(1, _all_except("W")) + _allowed(2, STANDARD_AAS) + _allowed(3, _all_except("W"))
        config = _config(
            allowed_substitutions=list(reversed(allowed)),
            excluded_substitutions={"at_positions": {1: "W", 3: "W"}},
        )
        assert _substitutions(config) == {(m.position, m.mt) for m in allowed}

    def test_zero_indexed_allowed_substitutions_are_compared_by_position(self):
        allowed = [
            Mutation(wt=WILDTYPE[index], position=index, mt=residue, one_indexed=False)
            for index in range(len(WILDTYPE))
            for residue in STANDARD_AAS
            if residue not in (WILDTYPE[index], "C")
        ]
        config = _config(allowed_substitutions=allowed, excluded_substitutions={"everywhere": "C"})
        assert config.allowed_substitutions == allowed

    def test_empty_exclusions_match_a_complete_allow_list(self):
        allowed = _allowed(1, STANDARD_AAS) + _allowed(2, STANDARD_AAS) + _allowed(3, STANDARD_AAS)
        config = _config(allowed_substitutions=allowed, excluded_substitutions={})
        assert config.allowed_substitutions == allowed

    def test_different_lists_are_rejected(self):
        with pytest.raises(ValidationError, match="different design spaces"):
            _config(
                allowed_substitutions=_allowed(1, "AG"),
                excluded_substitutions={"everywhere": "C"},
            )
