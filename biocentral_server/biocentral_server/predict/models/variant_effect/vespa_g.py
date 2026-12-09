import torch
import numpy as np

from typing import List, Any, Dict, Optional
from biotrainer_core.data_classes import Protocol, Mutation
from vespag import (
    ScoreNormalizer,
    compute_mutation_score,
    mask_non_mutations,
    generate_sav_landscape,
)

from ..base_model import (
    BaseModel,
    ModelMetadata,
    ModelOutputMetaData,
    OutputType,
)
from ..biocentral_prediction_model import BiocentralPredictionModel

from ....server_management import PredictionOutput
from ....server_management.shared_endpoint_models import MutationOutput, MutationScore, PredictionKind


class VespaG(BaseModel):
    """VespaG model for variant effect prediction.

    Predicts effects of single amino acid variants on protein function.
    """

    def __init__(self, batch_size: int):
        super().__init__(
            batch_size=batch_size,
            uses_ensemble=False,
            requires_mask=False,
            requires_transpose=False,
        )
        self.zero_based_mutations = False  # VespaG default
        self.mutations_per_protein = {}  # Calculated during predict
        self.normalizer = ScoreNormalizer("minmax")
        self.prediction_name = "variant_effect"

    @staticmethod
    def get_metadata() -> ModelMetadata:
        return ModelMetadata(
            name=BiocentralPredictionModel.VespaG,
            protocol=Protocol.residue_to_class,  # TODO residue_to_value / mutation
            description="Single amino acid variant effect prediction based on VESPA and GEMME models",
            authors="Céline Marquet, Julius Schlensok, Marina Abakarova, Burkhard Rost, Elodie Laine",
            model_link="https://github.com/JSchlensok/VespaG",
            citation="https://doi.org/10.1093/bioinformatics/btae621",
            licence="GPL-3.0",
            outputs=[
                ModelOutputMetaData(
                    name="variant_effect",
                    description="Prediction of the effect of amino acid mutations on protein function",
                    output_type=OutputType.MUTATION,
                    value_type="float",
                    # Scores are normalized between 0 and 1
                    value_range=(0.0, 1.0),
                    unit="score",
                )
            ],
            model_size="2.6 MB",
            training_data_link="https://zenodo.org/records/11085958",
            embedder="facebook/esm2_t36_3B_UR50D",  # Smaller model for testing: facebook/esm2_t33_650M_UR50D
        )

    def _prepare_inputs(self, embeddings):
        """Prepare embeddings for VespaG prediction.

        VespaG expects ESM2-T36 embeddings (2560-dim).
        Returns list of batches with single sequences.
        """
        return [
            {"input": embedding.unsqueeze(0).numpy()}
            for embedding in embeddings.values()
        ]

    def _predict_implementation(self, sequences: Dict[str, str], embeddings):
        inputs = self._prepare_inputs(embeddings=embeddings)
        embedding_ids = list(embeddings.keys())
        self.mutations_per_protein = generate_sav_landscape(
            sequences=sequences,
            zero_based_mutations=self.zero_based_mutations,
            tqdm=False,
        )
        vespag_scores = {}
        for seq_idx, sequence_embedding in enumerate(inputs):
            seq_id= embedding_ids[seq_idx]

            # Run ONNX inference
            raw_output = self._run_backend_inference_single(batch=sequence_embedding)
            y = torch.from_numpy(np.float32(np.stack(raw_output[0]))).squeeze(0)

            y = mask_non_mutations(y, sequences[seq_id])
            vespag_scores[seq_id] = y.detach().numpy()

        self.normalizer.fit(
            np.concatenate([y.flatten() for y in vespag_scores.values()])
        )
        model_output = {self.prediction_name: vespag_scores}
        return self._post_process(
            model_output=model_output, embedding_ids=embedding_ids
        )

    @staticmethod
    def _to_mutation(mutation) -> Mutation:
        savs = list(mutation.savs)
        if len(savs) != 1:
            raise ValueError(f"Only single amino acid variants are supported, got: {mutation}")
        sav = savs[0]
        return Mutation(wt=sav.from_aa, position=sav.position, mt=sav.to_aa, one_indexed=sav.one_indexed)

    def _post_process(
        self,
        model_output: Dict[str, Any],
        embedding_ids: List[str],
        label_maps: Optional[Dict[str, Dict[int, str]]] = None,
    ) -> Dict[str, List[PredictionOutput]]:
        output = self.get_metadata().outputs[0]
        return {
            seq_id: [
                MutationOutput(
                    kind=PredictionKind.MUTATION,
                    output=output,
                    values=[
                        MutationScore(
                            mutation=self._to_mutation(mutation),
                            value=compute_mutation_score(y, mutation, normalizer=self.normalizer),
                        )
                        for mutation in self.mutations_per_protein[seq_id]
                    ],
                )
            ]
            for seq_id, y in model_output[self.prediction_name].items()
        }
