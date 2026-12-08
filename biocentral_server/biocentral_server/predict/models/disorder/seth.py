import torch
import numpy as np

from typing import Dict
from biotrainer_core.data_classes import Protocol

from ..base_model import (
    BaseModel,
    ModelMetadata,
    ModelOutputMetaData,
    OutputType,
)
from ..biocentral_prediction_model import BiocentralPredictionModel


class Seth(BaseModel):
    """SETH model for predicting protein disorder.
    """

    def __init__(self, batch_size: int):
        super().__init__(
            batch_size=batch_size,
            uses_ensemble=False,
            requires_mask=False,
            requires_transpose=False,
        )

    @staticmethod
    def get_metadata() -> ModelMetadata:
        return ModelMetadata(
            name=BiocentralPredictionModel.Seth,
            protocol=Protocol.residue_to_value,
            description="SETH model for predicting nuances of residue disorder in proteins",
            authors="Dagmar Ilzhoefer, Michael Heinzinger, Burkhard Rost",
            model_link="https://github.com/DagmarIlz/SETH",
            citation="https://doi.org/10.1101/2022.06.23.497276",
            licence="GPL-3.0",
            outputs=[
                ModelOutputMetaData(
                    name="disorder_chezod",
                    description="Disorder scores: Below 8 - disorder, Above 8 - order, "
                    "as defined by CheZOD Z-scores: "
                    "https://doi.org/10.1007/978-1-0716-0524-0_15",
                    output_type=OutputType.PER_RESIDUE,
                    value_type="float",
                    higher_is="ordered",
                    threshold=8.0,
                )
            ],
            model_size="575.1 KB",
            training_data_link="http://data.bioembeddings.com/public/design/",
            embedder="Rostlab/prot_t5_xl_uniref50",
        )

    def _predict_implementation(self, sequences: Dict[str, str], embeddings):
        inputs = self._prepare_inputs(embeddings=embeddings)
        embedding_ids = list(embeddings.keys())
        results = []

        for batch in inputs:
            # Run ONNX inference
            raw_output = self._run_backend_inference_single(batch=batch)
            # ONNX returns list of outputs, take first one
            diso_Yhat = self._finalize_raw_prediction(
                torch.from_numpy(np.float32(np.stack(raw_output[0])))
            )

            results.extend(diso_Yhat)

        model_output = {"disorder_chezod": results}
        return self._post_process(
            model_output=model_output, embedding_ids=embedding_ids
        )
