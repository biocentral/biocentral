"""Unit tests for the evaluations a simulated engineering campaign makes of its round models.

The models are trained for real on a small linear landscape and handed to the simulation
task as an iteration hands them over. Only the embedding database, which needs a running
embedder, is replaced.
"""

import base64
import contextlib
import json
import tempfile
from pathlib import Path

import torch
from biotrainer_core.data_classes import SequenceData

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
from biocentral_server.active_learning.surrogate import (
    BiotrainerSurrogate,
    checkpoints_of,
)
from biocentral_server.server_management import (
    ActiveLearningIterationResult,
    ActiveLearningScreeningSimulationResult,
    BiocentralModelResult,
    TaskDTO,
    TaskStatus,
)
from biotrainer.training import BiotrainerModel

N_VARIANTS = 150
N_TRAIN, N_VAL = 30, 6
WEIGHTS = torch.tensor([1.0, -2.0, 0.5, 3.0, -1.0])
WILDTYPE = "AAAA"


def _embeddings():
    return torch.randn(
        N_VARIANTS, len(WEIGHTS), generator=torch.Generator().manual_seed(1)
    )


def _variant(index):
    """The index in base 5, as the residues of a variant of the wildtype's length."""
    return "".join("ACDEF"[index // 5**digit % 5] for digit in range(len(WILDTYPE)))


def _landscape():
    labels = _embeddings() @ WEIGHTS
    return [
        SequenceData(seq_id=f"v{i}", seq=_variant(i), label=str(labels[i].item()))
        for i in range(N_VARIANTS)
    ]


def _task(model_type=ActiveLearningModelType.GAUSSIAN_PROCESS):
    campaign = ActiveLearningEngineeringCampaignConfig(
        name="sim",
        model_type=model_type,
        optimization_mode=ActiveLearningOptimizationMode.MAXIMIZE,
        embedder_name="one_hot_encoding",
        wildtype_sequence=WILDTYPE,
    )
    simulation = ActiveLearningEngineeringSimulationConfig(
        simulation_data=_landscape(),
        start_ids=["v0", "v1"],
        n_suggestions_per_iteration=1,
        n_candidates_per_iteration=3,
        stopping_config=ActiveLearningStoppingConfig(max_labels_budget=2),
    )
    return ActiveLearningEngineeringSimulationTask(campaign, simulation)


def _evaluating_task():
    """A task with the landscape embedded, as before its first round. The embeddings come
    back reversed and re-identified, as a real embedder would return them."""
    task = _task()
    by_hash = {
        row.get_hash(): embedding for row, embedding in zip(_landscape(), _embeddings())
    }

    def embed(
        embedder_name,
        sequence_input,
        reduced,
        update_dto_callback=None,
        custom_tokenizer_config=None,
        seed=None,
    ):
        return None, [
            SequenceData(
                seq_id=row.get_hash(), seq=row.seq, embedding=by_hash[row.get_hash()]
            )
            for row in reversed(sequence_input)
        ]

    task._pre_embed_with_db = embed
    task._load_landscape(lambda _dto: None)
    return task


@contextlib.contextmanager
def _trained():
    """A round's model, with the ids of the variants it was trained and validated on."""
    embeddings, landscape = _embeddings(), _landscape()

    def row(index, set_name, seq_id=None, labelled=True):
        return SequenceData(
            seq_id=seq_id or landscape[index].seq_id,
            seq=landscape[index].seq,
            embedding=embeddings[index],
            attributes={
                "set": set_name,
                **({"target": landscape[index].label} if labelled else {}),
            },
        )

    train = [row(i, "train") for i in range(2, 2 + N_TRAIN)]
    val = [row(i, "val") for i in range(2 + N_TRAIN, 2 + N_TRAIN + N_VAL)]
    candidates = [
        row(i, "pred", seq_id=f"candidate{i}", labelled=False)
        for i in range(2 + N_TRAIN + N_VAL, 2 + N_TRAIN + N_VAL + 8)
    ]
    dummy = SequenceData(
        seq_id="DummyTestSeq",
        seq="GG",
        embedding=torch.zeros(len(WEIGHTS)),
        attributes={"set": "test", "target": "0"},
    )
    input_data = [*train, *val, dummy, *candidates]
    with tempfile.TemporaryDirectory() as output_dir:
        result = BiotrainerModel().train(
            config={
                "protocol": "sequence_to_value",
                "model_choice": "GP",
                "embedder_name": "one_hot_encoding",
                "num_epochs": 40,
                "patience": 40,
                "seed": 42,
                "output_dir": output_dir,
            },
            input_data=input_data,
            write_to_file=False,
        )
        yield (
            result,
            BiocentralModelResult(
                model_result=result,
                logging_file="",
                checkpoints=checkpoints_of(
                    {
                        path.name: path.read_bytes()
                        for path in Path(result.config["log_dir"]).iterdir()
                        if path.suffix != ".log"
                    }
                ),
            ),
            {row.seq_id for row in train},
            {row.seq_id for row in val},
        )


def _train_round(task, iteration):
    with _trained() as (result, model, train_ids, validation_ids):
        task._iteration = iteration
        task._evaluate_round_model(model, train_ids, validation_ids)
    return result, train_ids | validation_ids


def _by_target(task):
    grouped = {}
    for evaluation in task.al_simulation_result.evaluations:
        grouped.setdefault(evaluation.target, []).append(evaluation)
    return grouped


class TestModels:
    def test_every_model_is_evaluated(self):
        assert _task()._trains_a_model()

    def test_the_random_baseline_has_no_model_to_evaluate(self):
        task = _task(model_type=ActiveLearningModelType.RANDOM)
        assert not task._trains_a_model()

    def test_a_round_model_knows_the_variants_it_was_trained_and_validated_on(self):
        task = _evaluating_task()
        _, seen = _train_round(task, iteration=1)
        _, files = task._latest_model
        metadata = json.loads(files["al_bundle.json"])
        assert set(metadata["train_ids"]) | set(metadata["validation_ids"]) == seen
        assert len(metadata["validation_ids"]) == N_VAL


class TestEveryRound:
    def test_train_validation_and_landscape_are_evaluated_for_the_round(self):
        task = _evaluating_task()
        _, seen = _train_round(task, iteration=2)

        evaluated = _by_target(task)
        (train,) = evaluated["train"]
        assert (train.iteration, train.n_evaluated) == (2, N_TRAIN)
        # The model fits the variants it was trained on
        assert {m.name: m.mean for m in train.metrics}["spearman"] > 0.9

        (validation,) = evaluated["validation"]
        assert (validation.iteration, validation.n_evaluated) == (2, N_VAL)

        (landscape,) = evaluated["landscape"]
        assert landscape.iteration == 2
        # Only variants the model has not seen are evaluated
        assert landscape.n_evaluated == N_VARIANTS - len(seen)
        metrics = {metric.name: metric.mean for metric in landscape.metrics}
        # A GP on a linear landscape ranks it well; a bundle conditioned on the wrong
        # data would not, nor would embeddings that do not line up with the labels
        # (the stub returns them reversed)
        assert metrics["spearman"] > 0.9
        assert metrics["precision_top_10pct"] > 0.5

    def test_the_error_is_reported_by_mutational_distance(self):
        task = _evaluating_task()
        _train_round(task, iteration=1)

        (landscape,) = _by_target(task)["landscape"]
        names = {metric.name for metric in landscape.metrics}
        for distance_to in ("nearest_seen", "wildtype"):
            assert any(name.startswith(f"mae_{distance_to}_") for name in names)
            assert any(name.startswith(f"bias_{distance_to}_") for name in names)

    def test_each_round_adds_its_own_evaluations(self):
        task = _evaluating_task()
        _train_round(task, iteration=1)
        _train_round(task, iteration=2)
        for evaluations in _by_target(task).values():
            assert [e.iteration for e in evaluations] == [1, 2]


class TestFinalModel:
    def _finished_task(self):
        task = _evaluating_task()
        _train_round(task, iteration=1)
        last, seen = _train_round(task, iteration=2)
        task._finalize()
        return task, last, seen

    def test_last_rounds_model_is_returned_with_the_result(self):
        task, last, _ = self._finished_task()
        final_model = task.al_simulation_result.final_model
        assert (
            final_model.model_result.derived_values.model_hash
            == last.derived_values.model_hash
        )
        # The predictions of the round would dwarf the model itself
        assert final_model.model_result.predictions == []
        assert {checkpoint.name for checkpoint in final_model.checkpoints} >= {
            "hold_out_checkpoint.safetensors",
            "out.json",
            "al_bundle.json",
        }

    def test_the_model_survives_the_wire_and_loads(self, tmp_path):
        task, _, seen = self._finished_task()
        # Server to client: raw bytes cannot be JSON, so they travel as base64 text
        received = ActiveLearningScreeningSimulationResult.model_validate_json(
            task.al_simulation_result.model_dump_json()
        )
        for checkpoint in received.final_model.checkpoints:
            (tmp_path / checkpoint.name).write_bytes(
                base64.b64decode(checkpoint.checkpoint)
            )

        BiotrainerSurrogate.load(tmp_path)
        metadata = json.loads((tmp_path / "al_bundle.json").read_text())
        assert metadata["iteration"] == 2
        assert set(metadata["train_ids"]) | set(metadata["validation_ids"]) == seen
        assert metadata["embedder_name"] == "one_hot_encoding"


class TestIterationHandOver:
    def test_the_model_stays_with_the_simulation_and_is_not_an_update_for_clients(self):
        task = _evaluating_task()
        updates = []
        with _trained() as (_, model, _, validation_ids):
            iteration_result = ActiveLearningIterationResult(
                iteration=1, results=[], suggestions=[]
            )
            task.run_subtask = lambda _subtask: iter(
                [
                    TaskDTO(
                        status=TaskStatus.FINISHED,
                        al_iteration_result=iteration_result,
                        biocentral_model_result=model,
                        al_validation_ids=validation_ids,
                    )
                ]
            )
            result = task._run_single_iteration(
                iteration_number=1,
                n_to_suggest=1,
                coefficient=0.5,
                current_training_data=[
                    SequenceData(seq_id="v0", seq="MA", label="1.0", set="train")
                ],
                update_dto_callback=updates.append,
            )

        assert result == iteration_result
        assert {e.target for e in task.al_simulation_result.evaluations} == {
            "train",
            "validation",
            "landscape",
        }
        assert [
            (update.biocentral_model_result, update.al_validation_ids)
            for update in updates
        ] == [(None, None)]
