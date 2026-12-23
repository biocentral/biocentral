"""Unit tests for the temporary training task that simulated campaigns train their rounds with."""

import base64
from pathlib import Path

import torch
from biotrainer_core.data_classes import SequenceData

from biocentral_server.custom_models.biotrainer_task import BiotrainerTempTask
from biocentral_server.server_management import TaskStatus

_WEIGHTS = torch.tensor([1.0, -2.0, 0.5])
_SET_RESIDUE = {"train": "M", "val": "K", "test": "G", "pred": "W"}


def _rows(set_name, n, generator, labelled=True):
    embeddings = torch.randn(n, len(_WEIGHTS), generator=generator)
    targets = embeddings @ _WEIGHTS
    return [
        SequenceData(
            seq_id=f"{set_name}{idx}",
            seq=_SET_RESIDUE[set_name] + "A" * (idx + 1),
            embedding=embeddings[idx],
            attributes={
                "set": set_name,
                **({"target": str(targets[idx].item())} if labelled else {}),
            },
        )
        for idx in range(n)
    ]


def _data():
    generator = torch.Generator().manual_seed(0)
    return [
        *_rows("train", 20, generator),
        *_rows("val", 4, generator),
        *_rows("test", 3, generator),
        *_rows("pred", 5, generator, labelled=False),
    ]


def _task():
    return BiotrainerTempTask(
        config_dict={
            "protocol": "sequence_to_value",
            "model_choice": "FNN",
            "embedder_name": "one_hot_encoding",
            "num_epochs": 5,
            "patience": 5,
            "seed": 42,
        },
        training_data_with_embeddings=_data(),
    )


def test_the_model_is_returned_as_its_files_after_its_directory_is_deleted():
    dto = _task().run_task(lambda _dto: None)

    model = dto.biocentral_model_result
    assert dto.status == TaskStatus.FINISHED
    assert not Path(model.model_result.config["log_dir"]).exists()
    files = {
        checkpoint.name: base64.b64decode(checkpoint.checkpoint)
        for checkpoint in model.checkpoints
    }
    assert "hold_out_checkpoint.safetensors" in files
    assert not [name for name in files if name.endswith(".log")]


def test_the_result_keeps_the_predictions_of_the_unlabelled_rows():
    dto = _task().run_task(lambda _dto: None)
    assert len(dto.biocentral_model_result.model_result.predictions) == 5
