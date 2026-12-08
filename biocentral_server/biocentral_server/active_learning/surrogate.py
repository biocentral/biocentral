import base64
from abc import ABC, abstractmethod
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np
import torch
from biotrainer_core.data_classes import Protocol
from safetensors import safe_open

from biotrainer.training import BiotrainerModel

from ..server_management import BiocentralModelResult, BiotrainerCheckpoint

RESULT_FILE = "out.json"
METADATA_FILE = "al_bundle.json"


def files_of(model: BiocentralModelResult) -> Dict[str, bytes]:
    """Trained model checkpoints and result without predictions."""
    files = {
        checkpoint.name: base64.b64decode(checkpoint.checkpoint)
        for checkpoint in model.checkpoints
    }
    files[RESULT_FILE] = (
        model.model_result.model_copy(update={"predictions": []})
        .model_dump_json(exclude_none=True)
        .encode()
    )
    return files


def checkpoints_of(files: Dict[str, bytes]) -> List[BiotrainerCheckpoint]:
    """Files as checkpoints, in base64 text"""
    return [
        BiotrainerCheckpoint(name=name, checkpoint=base64.b64encode(content))
        for name, content in files.items()
    ]


def write_files(files: Dict[str, bytes], directory: Path) -> None:
    directory.mkdir(parents=True, exist_ok=True)
    for name, content in files.items():
        (directory / name).write_bytes(content)


class TrainedSurrogate(ABC):
    """A model trained in a round to predict labels of embedded variants."""

    @classmethod
    @abstractmethod
    def load(cls, directory: Path) -> "TrainedSurrogate":
        """Load the model from its files, which have to outlive it."""

    @abstractmethod
    def predict(self, embeddings: torch.Tensor) -> Tuple[np.ndarray, np.ndarray]:
        """Predicted means and standard deviations for the rows of an embedding matrix, as
        the embedder produced them.

        Notes:
            The standard deviation is the model's own uncertainty estimate, so it is not
            comparable across model types.
        """


class BiotrainerSurrogate(TrainedSurrogate):
    """A biotrainer model.

    Notes:
        Dimension reduction is applied by the model, which reads its fitted transform from
        the directory when predicting.
    """

    # TODO set dynamically
    _BATCH_SIZE = 4096
    # TODO set in biotrainer
    _CHUNK_SIZE = 8192

    def __init__(self, model: BiotrainerModel):
        self._inferencer = model.inferencer()
        if self._inferencer.protocol in Protocol.classification_protocols():
            raise NotImplementedError(
                "Only regression models can predict means and standard deviations!"
            )

    @classmethod
    def load(cls, directory: Path) -> "BiotrainerSurrogate":
        result_file = directory / RESULT_FILE
        model = BiotrainerModel.from_training_result(result_file)
        if model.training_result.config["model_choice"] == "GP":
            cls._require_gp_training_data(directory)
        model.training_result.config["batch_size"] = cls._BATCH_SIZE
        return cls(model)

    @staticmethod
    def _require_gp_training_data(directory: Path) -> None:
        """A GP loaded without its training data predicts from dummy rows, so refuse it."""
        for checkpoint in directory.glob("*_checkpoint.safetensors"):
            with safe_open(checkpoint, framework="pt") as file:
                if "train_x" not in file.keys():
                    raise RuntimeError(
                        f"The GP checkpoint {checkpoint.name} was written by an old biotrainer and holds no training, "
                        "so it can't be used for prediction!"
                    )

    def predict(self, embeddings: torch.Tensor) -> Tuple[np.ndarray, np.ndarray]:
        """Predictions for the rows of an embedding matrix.

        Returns:
            Mean and standard deviation: over MC dropout passes for an FNN, the predictive
            one for a GP, which includes the noise of its likelihood.
        """
        means = np.empty(len(embeddings))
        stds = np.empty(len(embeddings))
        for start in range(0, len(embeddings), self._CHUNK_SIZE):
            chunk = embeddings[start : start + self._CHUNK_SIZE]
            predictions = self._inferencer.from_embeddings_with_monte_carlo_dropout(
                {str(start + row): embedding for row, embedding in enumerate(chunk)}
            )
            for prediction in predictions:
                means[int(prediction.seq_id)] = float(prediction.prediction)
                stds[int(prediction.seq_id)] = float(prediction.mcd_std)
        return means, stds
