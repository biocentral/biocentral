"""Unit tests for capturing, reloading and predicting with a trained model's bundle.

The models are trained for real on a small linear landscape.
"""

import json
import tempfile
from pathlib import Path

import numpy as np
import pytest
import torch
from biotrainer_core.data_classes import SequenceData
from safetensors.torch import load_file, save_file

from biocentral_server.active_learning.model_bundle import ModelBundle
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


def _pred_embeddings():
    return torch.stack(
        [row.embedding for row in _input_data() if row.seq_id.startswith("pred")]
    )


def _expected(result):
    by_id = {p.seq_id: float(p.prediction) for p in result.predictions}
    return np.array([by_id[f"pred{i}"] for i in range(len(by_id))])


def _bundle_of(result, directory, metadata=None):
    files = ModelBundle.collect_files(result, metadata or {})
    ModelBundle.write_files(files, Path(directory))
    return ModelBundle.load(Path(directory))


class TestRoundTrip:
    def test_gp_predicts_what_the_training_run_predicted(self):
        with tempfile.TemporaryDirectory() as output, tempfile.TemporaryDirectory() as kept:
            result = _train("GP", output)
            bundle = _bundle_of(result, kept)
        np.testing.assert_allclose(
            bundle.predict(_pred_embeddings()), _expected(result), atol=1e-3
        )

    def test_gp_with_pca_reduces_raw_embeddings_itself(self):
        config = {"dimension_reduction_method": "pca", "n_reduced_components": 3}
        with tempfile.TemporaryDirectory() as output, tempfile.TemporaryDirectory() as kept:
            result = _train("GP", output, **config)
            bundle = _bundle_of(result, kept)
            assert any(Path(kept).glob("pca_*_transform.pkl"))
            # The transform is read from the bundle's directory when predicting
            reloaded = bundle.predict(_pred_embeddings())
        np.testing.assert_allclose(reloaded, _expected(result), atol=1e-3)

    def test_fnn_predicts_what_the_training_run_predicted(self):
        with tempfile.TemporaryDirectory() as output, tempfile.TemporaryDirectory() as kept:
            result = _train("FNN", output)
            bundle = _bundle_of(result, kept)
        expected = _expected(result)
        reloaded = bundle.predict(_pred_embeddings())
        # Both are means over 30 stochastic MC-dropout passes
        assert np.corrcoef(reloaded, expected)[0, 1] > 0.99
        assert np.abs(reloaded - expected).mean() < 0.15

    def test_chunking_does_not_change_predictions(self):
        with tempfile.TemporaryDirectory() as output, tempfile.TemporaryDirectory() as kept:
            bundle = _bundle_of(_train("GP", output), kept)
        embeddings = _pred_embeddings()
        np.testing.assert_allclose(
            bundle.predict(embeddings, chunk_size=5),
            bundle.predict(embeddings, chunk_size=100),
            atol=1e-5,
        )


class TestOutdatedCheckpoints:
    def test_a_gp_checkpoint_without_its_training_data_is_refused(self):
        # Checkpoints from before biotrainer saved the data predict from dummy rows
        with tempfile.TemporaryDirectory() as output, tempfile.TemporaryDirectory() as kept:
            files = ModelBundle.collect_files(_train("GP", output), {})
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
            ModelBundle.write_files(files, Path(kept))
            with pytest.raises(RuntimeError, match="training data"):
                ModelBundle.load(Path(kept))


class TestFiles:
    def test_files_hold_the_model_but_neither_logs_nor_predictions(self):
        with tempfile.TemporaryDirectory() as output:
            result = _train("GP", output)
            files = ModelBundle.collect_files(result, {})
        assert "hold_out_checkpoint.safetensors" in files
        assert not [name for name in files if name.endswith(".log")]
        assert json.loads(files["al_bundle.json"]) == {}
        # The predictions of the training run would dwarf the model itself
        assert b"pred0" not in files["out.json"]
        assert b"mcd_predictions" not in files["out.json"]
