import torch
import numpy as np

from typing import List, Dict, Optional
from biotrainer_core.data_classes import Protocol

from ..base_model import (
    BaseModel,
    ModelMetadata,
    ModelOutputMetaData,
    OutputClass,
    OutputType,
)
from ..biocentral_prediction_model import BiocentralPredictionModel

from ....server_management import PredictionOutput


class ProtT5Conservation(BaseModel):
    """ProtT5Conservation model for residue conservation prediction.

    Simple per-residue prediction model.
    """

    def __init__(self, batch_size):
        super().__init__(
            batch_size=batch_size,
            uses_ensemble=False,
            requires_mask=False,
            requires_transpose=False,
        )

    @staticmethod
    def get_metadata() -> ModelMetadata:
        return ModelMetadata(
            name=BiocentralPredictionModel.ProtT5Conservation,
            protocol=Protocol.residue_to_class,
            description="VESPA model for protein residue conservation prediction",
            authors="C{'{e}}line Marquet and Michael Heinzinger and Tobias Olenyi and Christian Dallago and Kyra Erckert and Michael Bernhofer and Dmitrii Nechaev and Burkhard Rost",
            model_link="https://github.com/Rostlab/VESPA",
            citation="https://doi.org/10.1007/s00439-021-02411-y",
            licence="AGPL-3.0",
            outputs=[
                ModelOutputMetaData(
                    name="conservation",
                    description="Per-residue evolutionary conservation prediction, "
                    "as defined by 10.1093/bioinformatics/bth070",
                    output_type=OutputType.PER_RESIDUE,
                    value_type="str",
                    classes=[
                        OutputClass(
                            shortcut="0",
                            label="Variable",
                            description="Residue is evolutionarily variable",
                        ),
                        OutputClass(
                            shortcut="1",
                            label="Variable",
                            description="Residue is evolutionarily variable",
                        ),
                        OutputClass(
                            shortcut="2",
                            label="Variable",
                            description="Residue is evolutionarily variable",
                        ),
                        OutputClass(
                            shortcut="3",
                            label="Variable",
                            description="Residue is evolutionarily variable",
                        ),
                        OutputClass(
                            shortcut="4",
                            label="Average",
                            description="Residue is equally conserved and variable",
                        ),
                        OutputClass(
                            shortcut="5",
                            label="Average",
                            description="Residue is equally conserved and variable",
                        ),
                        OutputClass(
                            shortcut="6",
                            label="Average",
                            description="Residue is equally conserved and variable",
                        ),
                        OutputClass(
                            shortcut="7",
                            label="Conserved",
                            description="Residue is evolutionarily conserved",
                        ),
                        OutputClass(
                            shortcut="8",
                            label="Conserved",
                            description="Residue is evolutionarily conserved",
                        ),
                    ],
                )
            ],
            model_size="926.7 KB",
            training_data_link="http://data.bioembeddings.com/public/design/",
            embedder="Rostlab/prot_t5_xl_uniref50",
        )

    def _predict_implementation(
        self, sequences: Dict[str, str], embeddings
    ) -> Dict[str, List[PredictionOutput]]:
        inputs = self._prepare_inputs(embeddings=embeddings)
        embedding_ids = list(embeddings.keys())
        results = []
        for batch in inputs:
            # Run ONNX inference
            raw_output = self._run_backend_inference_single(batch=batch)
            cons_Yhat = torch.from_numpy(np.float32(np.stack(raw_output[0])))
            cons_Yhat = self._finalize_raw_prediction(
                torch.max(cons_Yhat, dim=-1, keepdim=True)[1], dtype=np.byte
            )

            results.extend(cons_Yhat)

        model_output = {"conservation": results}
        return self._post_process(
            model_output=model_output, embedding_ids=embedding_ids
        )
