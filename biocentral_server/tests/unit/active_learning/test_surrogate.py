"""Unit tests for reloading and predicting with a trained model.

The models are trained on a small linear landscape.
"""

import tempfile
from pathlib import Path
from types import SimpleNamespace

import numpy as np
import pytest
import torch
from biotrainer_core.data_classes import Protocol, SequenceData
from safetensors.torch import load_file, save_file

from biocentral_server.active_learning.surrogate import (
    BiotrainerSurrogate,
    checkpoints_of,
    files_of,
    write_files,
)
from biocentral_server.server_management import BiocentralModelResult
from biotrainer.training import BiotrainerModel

_WEIGHTS = torch.tensor([1.0, -2.0, 0.5, 3.0, -1.0])
_SET_RESIDUE = {"train": "M", "val": "K", "test": "G", "pred": "W"}


def _rows(prefix, n, set_name, generator, labelled=True):
    embeddings = torch.randn(n, len(_WEIGHTS), generator=generator)
    targets = embeddings @ _WEIGHTS
    return [
        SequenceData(
            seq_id=f"{prefix}{idx}",
            seq=_SET_RESIDUE[set_name] + "A" * (idx + 1),
            embedding=embeddings[idx],
            attributes={
                "set": set_name,
                **({"target": str(targets[idx].item())} if labelled else {}),
            },
        )
        for idx in range(n)
    ]


def _input_data():
    generator = torch.Generator().manual_seed(0)
    return [
        *_rows("train", 40, "train", generator),
        *_rows("val", 8, "val", generator),
        *_rows("test", 4, "test", generator),
        *_rows("pred", 12, "pred", generator, labelled=False),
    ]


def _train(model_choice, output_dir, **config):
    """Train like the simulations do with nothing written other than the checkpoint."""
    return BiotrainerModel().train(
        config={
            "protocol": "sequence_to_value",
            "model_choice": model_choice,
            "embedder_name": "one_hot_encoding",
            "num_epochs": 40,
            "patience": 40,
            "seed": 42,
            "output_dir": output_dir,
            **config,
        },
        input_data=_input_data(),
        write_to_file=False,
    )


def _pred_rows():
    return [row for row in _input_data() if row.seq_id.startswith("pred")]


def _predict(surrogate, rows=None):
    """Means and standard deviations of the pred rows, in their order."""
    rows = rows or _pred_rows()
    predictions = surrogate.predict(rows)
    return tuple(
        np.array([predictions[row.seq_id][field] for row in rows]) for field in (0, 1)
    )


def _expected(result, field="prediction"):
    by_id = {p.seq_id: float(getattr(p, field)) for p in result.predictions}
    return np.array([by_id[f"pred{i}"] for i in range(len(by_id))])


def _model_of(result):
    """The model as the temporary training task returns it, while its directory exists."""
    return BiocentralModelResult(
        model_result=result,
        logging_file="",
        checkpoints=checkpoints_of(
            {
                path.name: path.read_bytes()
                for path in Path(result.config["log_dir"]).iterdir()
                if path.suffix != ".log"
            }
        ),
    )


def _surrogate_of(result, directory):
    write_files(files_of(_model_of(result)), Path(directory))
    return BiotrainerSurrogate.load(Path(directory))


class TestRoundTrip:
    @pytest.mark.parametrize("model_choice", ["GP", "FNN"])
    def test_reloaded_model_predicts_what_training_run_predicted(
        self, model_choice, monkeypatch
    ):
        # Small chunks, to check the predictions land on the right rows
        monkeypatch.setattr(BiotrainerSurrogate, "_CHUNK_SIZE", 5)
        with tempfile.TemporaryDirectory() as output, tempfile.TemporaryDirectory() as kept:
            result = _train(model_choice, output)
            surrogate = _surrogate_of(result, kept)
        means, stds = _predict(surrogate)
        # An FNN's are over 30 stochastic MC-dropout passes, so they only agree roughly
        expected = _expected(result)
        assert np.corrcoef(means, expected)[0, 1] > 0.99
        assert np.abs(means - expected).mean() < 0.15
        assert stds.mean() == pytest.approx(
            _expected(result, "mcd_std").mean(), rel=0.5
        )

    def test_gp_with_pca_reduces_raw_embeddings_itself(self):
        config = {"dimension_reduction_method": "pca", "n_reduced_components": 3}
        with tempfile.TemporaryDirectory() as output, tempfile.TemporaryDirectory() as kept:
            result = _train("GP", output, **config)
            surrogate = _surrogate_of(result, kept)
            assert any(Path(kept).glob("pca_*_transform.pkl"))
            # The transform is read from the model's directory when predicting
            means, _ = _predict(surrogate)
        np.testing.assert_allclose(means, _expected(result), atol=1e-3)

    def test_predictions_follow_the_ids_not_the_order_of_the_variants(self):
        with tempfile.TemporaryDirectory() as output, tempfile.TemporaryDirectory() as kept:
            surrogate = _surrogate_of(_train("GP", output), kept)
        rows = _pred_rows()
        means, _ = _predict(surrogate, rows)
        reversed_means, _ = _predict(surrogate, rows[::-1])
        np.testing.assert_allclose(reversed_means[::-1], means, atol=1e-5)


class TestOutdatedCheckpoints:
    def test_gp_checkpoint_without_its_training_data_is_refused(self):
        # Checkpoints from before biotrainer saved the data predict from dummy rows
        with tempfile.TemporaryDirectory() as output, tempfile.TemporaryDirectory() as kept:
            files = files_of(_model_of(_train("GP", output)))
            checkpoint = "hold_out_checkpoint.safetensors"
            with tempfile.TemporaryDirectory() as scratch:
                path = Path(scratch) / checkpoint
                path.write_bytes(files[checkpoint])
                state = {
                    key: value
                    for key, value in load_file(path).items()
                    if key not in ("train_x", "train_y")
                }
                save_file(state, path)
                files[checkpoint] = path.read_bytes()
            write_files(files, Path(kept))
            with pytest.raises(RuntimeError, match="old biotrainer"):
                BiotrainerSurrogate.load(Path(kept))


class TestClassification:
    def test_classification_model_is_refused(self):
        classifier = SimpleNamespace(
            inferencer=lambda: SimpleNamespace(protocol=Protocol.sequence_to_class)
        )
        with pytest.raises(NotImplementedError, match="regression"):
            BiotrainerSurrogate(classifier)
