"""A trained model of a simulated campaign round, with what it takes to reuse it."""

import json
from pathlib import Path
from typing import Any, Dict

import numpy as np
import torch
from biotrainer_core.data_classes import BiotrainerModelResult
from safetensors import safe_open

from biotrainer.training.inference import Inferencer

RESULT_FILE = "out.json"
METADATA_FILE = "al_bundle.json"
# Large batches make inference over a whole landscape fast
INFERENCE_BATCH_SIZE = 4096
PREDICTION_CHUNK_SIZE = 8192


class ModelBundle:
    """Checkpoint, fitted transforms and metadata of a model, loadable for inference.

    Notes:
        Embeddings go in as the embedder produced them (including delta embeddings, if
        the metadata says the model was trained on them). Dimension reduction is applied
        by the bundle, which reads its fitted transform from the bundle's directory when
        predicting, so the directory has to outlive the bundle.
    """

    def __init__(self, inferencer: Inferencer, metadata: Dict[str, Any]):
        self._inferencer = inferencer
        self.metadata = metadata

    @staticmethod
    def collect_files(
        result: BiotrainerModelResult, metadata: Dict[str, Any]
    ) -> Dict[str, bytes]:
        """Files of a model that was just trained, by name.

        Args:
            result: Training result, whose log_dir must still exist.
            metadata: Anything the model's user needs to know, e.g. how its input was embedded.

        Raises:
            FileNotFoundError: If the model's directory has been deleted already.
        """
        model_dir = Path(result.config["log_dir"])
        files = {
            path.name: path.read_bytes()
            for path in model_dir.iterdir()
            if path.is_file() and path.suffix != ".log"
        }

        # Not written by training without write_to_file, and without its predictions
        files[RESULT_FILE] = (
            result.model_copy(update={"predictions": []})
            .model_dump_json(exclude_none=True)
            .encode()
        )
        files[METADATA_FILE] = json.dumps(metadata).encode()
        return files

    @staticmethod
    def write_files(files: Dict[str, bytes], directory: Path) -> None:
        directory.mkdir(parents=True, exist_ok=True)
        for name, content in files.items():
            (directory / name).write_bytes(content)

    @staticmethod
    def _require_gp_training_data(directory: Path) -> None:
        """A GP loaded without its training data predicts from dummy rows, so refuse it."""
        for checkpoint in directory.glob("*_checkpoint.safetensors"):
            with safe_open(checkpoint, framework="pt") as file:
                if "train_x" not in file.keys():
                    raise RuntimeError(
                        f"The GP checkpoint {checkpoint.name} holds no training data, as it was "
                        "written by an older biotrainer, and cannot be used for prediction!"
                    )

    @classmethod
    def load(cls, directory: Path) -> "ModelBundle":
        result = BiotrainerModelResult.from_file(directory / RESULT_FILE)
        if result.config["model_choice"] == "GP":
            cls._require_gp_training_data(directory)
        # The directory the model was trained in is gone
        result.config["log_dir"] = str(directory)
        result.config["batch_size"] = INFERENCE_BATCH_SIZE
        inferencer, _ = Inferencer.from_training_result(result)
        metadata = json.loads((directory / METADATA_FILE).read_text())
        return cls(inferencer, metadata)

    def predict(
        self, embeddings: torch.Tensor, chunk_size: int = PREDICTION_CHUNK_SIZE
    ) -> np.ndarray:
        """Predictions for the rows of an embedding matrix.

        Notes:
            Same quantity as the training run reports: mean over MC dropout for FNN, predictive mean for GP.
        """
        predictions = np.empty(len(embeddings))
        for start in range(0, len(embeddings), chunk_size):
            chunk = embeddings[start : start + chunk_size]
            batch = self._inferencer.from_embeddings_with_monte_carlo_dropout(
                {str(start + offset): row for offset, row in enumerate(chunk)}
            )
            for prediction in batch:
                predictions[int(prediction.seq_id)] = float(prediction.prediction)
        return predictions
