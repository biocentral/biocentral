import torch
import numpy as np

from abc import ABC, abstractmethod
from biotrainer_core.data_classes import Protocol
from typing import List, Dict, Union, Any, Iterable, Optional

from .backend_onnx import LocalOnnxBackend
from .model_metadata import ModelMetadata

from ...model_utils import get_batched_data

from ....server_management import PredictionOutput
from ....server_management.shared_endpoint_models import (
    PredictionKind,
    PerResidueClassOutput,
    PerResidueValueOutput,
    PerSequenceClassOutput,
    PerSequenceValueOutput,
)


class BaseModel(ABC):
    """Base class for all prediction models.

    This class provides shared functionality for all prediction models,
    including preprocessing, postprocessing, and batching logic.
    Uses ONNX Runtime for local inference.
    """

    def __init__(
        self,
        batch_size: int,
        uses_ensemble: bool = False,
        requires_mask: bool = False,
        requires_transpose: bool = False,
    ):
        """
        Initialize the model.

        Args:
            batch_size: Batch size for predictions
            uses_ensemble: Whether the model uses multiple models (ensemble)
            requires_mask: Whether inputs need masking
            requires_transpose: Whether inputs need transposition
        """
        self.batch_size = batch_size
        self.uses_ensemble = uses_ensemble
        self.requires_mask = requires_mask
        self.requires_transpose = requires_transpose
        self.non_padded_embedding_lengths = {}  # Undo padding after predictions

        # Only one backend available at the moment (ONNX local)
        self._backend = LocalOnnxBackend(uses_ensemble=uses_ensemble,
                                        metadata=self.get_metadata())
        self._backend_initialized = False

    def __ensure_backend_initialized(self):
        """Lazy initialization - load backend only when first needed.

        This method should be called at the start of predict() to ensure
        the backend is initialized before inference.
        """
        if not self._backend_initialized:
            # Needs to be made generic of other backends come available again
            self._backend._init_onnx_backend()
            self._backend_initialized = True

    @property
    def model(self):
        """Delegate to backend's single ONNX model instance."""
        return self._backend.model

    @property
    def models(self):
        """Delegate to backend's ensemble ONNX model instances."""
        return self._backend.models

    # ** Inference backend calls. Two different functions for single / ensemble for better typing **
    def _run_backend_inference_single(self, batch: Dict[str, Any],
                                      output_names: Optional[List[str]] = None) -> Any:
        return self._backend.run_onnx_inference_single(batch=batch, output_names=output_names)

    def _run_backend_inference_ensemble(self, batch: Dict[str, Any],
                                        output_names: Optional[List[str]] = None) -> list[Any]:
        return self._backend.run_onnx_inference_ensemble(batch=batch, output_names=output_names)

    @staticmethod
    @abstractmethod
    def get_metadata() -> ModelMetadata:
        """Return model metadata."""
        raise NotImplementedError

    def _prepare_inputs(
        self, embeddings: Dict[str, torch.Tensor]
    ) -> Union[List[Dict[str, np.ndarray]], List[Dict[str, torch.Tensor]]]:
        """
        Prepare inputs for the model.

        Args:
            embeddings: Dictionary mapping sequence IDs to embeddings

        Returns:
            Batched inputs ready for model prediction
        """
        # Store original sequence lengths
        self.non_padded_embedding_lengths = {
            idx: embedding.shape[0] for idx, embedding in embeddings.items()
        }

        # Get batched data with attention masks if required
        return get_batched_data(
            batch_size=self.batch_size,
            protocol=self.get_metadata().protocol,
            input_name=self._infer_input_name(),
            data=embeddings.values(),
            mask=self.requires_mask,
        )

    def _infer_input_name(self) -> str:
        return self._backend.infer_input_name()

    def _transpose_batch(self, batch: Dict[str, Any]) -> Dict[str, Any]:
        """
        Transpose batch dimensions if required.

        Transposes 'input' tensor from (B, L, E) to (B, E, L).
        Always converts to PyTorch tensor and uses permute.

        Args:
            batch: Batch data

        Returns:
            Transposed batch data
        """
        if not self.requires_transpose:
            return batch

        result = {}
        input_name = self._infer_input_name()
        for k, v in batch.items():
            if k == input_name:
                if isinstance(v, np.ndarray):
                    v = torch.from_numpy(v)
                elif isinstance(v, Iterable):
                    v = torch.tensor(v)
                else:
                    raise ValueError(f"Unsupported type: {type(v)}")
                transposed = v.permute(0, 2, 1)
                # Convert back to numpy for ONNX compatibility
                result[k] = transposed.numpy()
            else:
                result[k] = v
        return result

    @staticmethod
    def _finalize_raw_prediction(tensor: torch.Tensor, dtype=None) -> List:
        """
        Do conversions on the raw onnx model predictions to finalize the model output.

        This includes detach, to cpu, squeezing, numpy, to dtype if provided

        Args:
            tensor: PyTorch tensor to convert
            dtype: Optional numpy dtype to convert the array to (e.g., np.byte)

        Returns:
            Python list on CPU with optional dtype conversion
        """
        result = tensor.detach().cpu()
        if len(tensor.shape) > 1:
            result = result.squeeze(dim=-1)

        result = result.numpy()

        # Convert to specified dtype if provided
        if dtype is not None:
            result = result.astype(dtype)

        return list(result)

    def predict(
        self, sequences: Dict[str, str], embeddings: Dict[str, torch.Tensor]
    ) -> Dict[str, List[PredictionOutput]]:
        """
        Run model prediction.

        Args:
            sequences: Dictionary mapping sequence hashes to amino acid sequences
            embeddings: Dictionary mapping sequence hashes to embeddings

        Returns:
            Model predictions
        """
        self.__ensure_backend_initialized()
        return self._predict_implementation(sequences, embeddings)

    @abstractmethod
    def _predict_implementation(
        self, sequences: Dict[str, str], embeddings: Dict[str, torch.Tensor]
    ) -> Dict[str, List[PredictionOutput]]:
        """
        Run model-specific prediction implementation. Must be overridden by subclasses.

        Args:
            sequences: Dictionary mapping sequence hashes to amino acid sequences
            embeddings: Dictionary mapping sequence hashes to embeddings

        Returns:
            Model predictions
        """
        raise NotImplementedError

    def _post_process(
        self,
        model_output: Dict[str, Any],
        embedding_ids: List[str],
        label_maps: Optional[Dict[str, Dict[int, str]]] = None,
    ) -> Dict[str, List[PredictionOutput]]:
        """
        Unified implementation for post-processing raw model output into typed outputs
        (per-residue / per-sequence, class / value). Each output carries its own metadata.

        Args:
            model_output: Raw model output as mapping from prediction_name to output.
            embedding_ids: List of sequence IDs
            label_maps: Mapping from prediction_name to mapping of prediction indices to string labels

        Returns:
            Mapping from embedding id to the typed outputs of this model
        """
        metadata = self.get_metadata()
        protocol = metadata.protocol
        output_metadata = {output.name: output for output in metadata.outputs}
        is_class = protocol in Protocol.classification_protocols()
        is_per_residue = protocol in Protocol.per_residue_protocols()

        typed_predictions: Dict[str, List[PredictionOutput]] = {}
        for prediction_name, outputs in model_output.items():
            if prediction_name not in output_metadata:
                raise ValueError(f"Output '{prediction_name}' is not declared in the metadata of {metadata.name.name}")
            output = output_metadata[prediction_name]
            label_map = label_maps.get(prediction_name) if label_maps else None
            if is_class and label_map is None:
                label_map = {}

            for embd_idx, prediction in enumerate(outputs):
                embedding_id = embedding_ids[embd_idx]

                if is_per_residue:
                    # Undo padding
                    prediction = list(prediction)[: self.non_padded_embedding_lengths[embedding_id]]
                    if is_class:
                        typed = PerResidueClassOutput(
                            kind=PredictionKind.PER_RESIDUE_CLASS,
                            output=output, values="".join(label_map.get(int(y), str(y)) for y in prediction)
                        )
                    else:
                        typed = PerResidueValueOutput(kind=PredictionKind.PER_RESIDUE_VALUE, output=output, values=[float(y) for y in prediction])
                elif is_class:
                    typed = PerSequenceClassOutput(kind=PredictionKind.PER_SEQUENCE_CLASS, output=output, values=label_map.get(int(prediction), str(prediction)))
                else:
                    typed = PerSequenceValueOutput(kind=PredictionKind.PER_SEQUENCE_VALUE, output=output, values=float(prediction))

                typed_predictions.setdefault(embedding_id, []).append(typed)

        return typed_predictions
