from __future__ import annotations

import os
import shutil
import tempfile

from typing import Dict, Any, List, Optional


from biocentral_api import (
    BiotrainerModelResult,
    BiotrainerInferenceResult,
    PredictionOutput,
    ProteinAnalysisResult,
    SequenceData,
    ProjectionResult,
    PerplexityResult,
)
from biocentral_api.clients import EmbeddingsResult

from ..base import NotAvailableError
from ..persistence import PathProvider


class LocalBackend:
    """Backend that executes operations locally using biotrainer.

    Requires: pip install biocentral[local]
    """

    def __init__(self, device: Optional[str] = None):
        try:
            import torch
            import pymmseqs
            from biotrainer.training import BiotrainerModel
            from biotrainer.embedding import EmbeddingAPI
            self._cached_embd_api: Optional[EmbeddingAPI] = None
            self._device = device

        except ImportError:
            raise ImportError(
                "Local mode requires biotrainer and pymmseqs. Install with: pip install biocentral[local]"
            )

    def _biotrainer_embed_api(self, embedder_name: str, use_half_precision: bool):
        from biotrainer.embedding import EmbeddingAPI

        if self._cached_embd_api is not None:
            if (self._cached_embd_api._embedder_name == embedder_name and
                    self._cached_embd_api._use_half_precision == use_half_precision and
                    self._cached_embd_api._device == self._device):
                return self._cached_embd_api

        embed_api = EmbeddingAPI(
            embedder_name=embedder_name,
            custom_tokenizer_config=None,
            use_half_precision=use_half_precision,
            device=self._device,
            finetuning_config=None,
        )
        self._cached_embd_api = embed_api
        return self._cached_embd_api

    def embed(
            self,
            embedder_name: str,
            sequence_data: List[SequenceData],
            reduce: bool = True,
            use_half_precision: bool = False,
    ) -> EmbeddingsResult:
        from biotrainer.embedding import EmbeddingAPI
        from biotrainer_core.data_classes import Protocol

        embd_api: EmbeddingAPI = self._biotrainer_embed_api(
            embedder_name=embedder_name,
            use_half_precision=use_half_precision,
        )
        protocol = (
            Protocol.using_per_sequence_embeddings()[0]
            if reduce
            else Protocol.using_per_residue_embeddings()[0]
        )
        hash2id: Dict[str, str] = {
            seq.get_hash(): seq.seq_id for seq in sequence_data
        }

        embeddings_file = embd_api.compute_embeddings(
            input_data=sequence_data,
            protocol=protocol,
            output_dir=PathProvider.get_embeddings_dir(),
        )

        return EmbeddingsResult(hash2id=hash2id, embeddings_file_str=embeddings_file)

    def train(
            self, config: Dict[str, Any], training_data: List[SequenceData]
    ) -> BiotrainerModelResult:
        from biotrainer.training import BiotrainerModel

        # Add output_dir to config if not set
        output_dir = (
            PathProvider.get_models_dir()
        )  # Automatically creates model_hash directory in biotrainer
        config_copy = dict(config)
        config_copy["output_dir"] = str(output_dir)

        # Add device if not set
        if self._device is not None and "device" not in config_copy:
            config_copy["device"] = str(self._device)

        model = BiotrainerModel()
        result = model.train(config=config_copy, input_data=training_data)

        return result

    def inference(
            self, model_hash: str, inference_data: Dict[str, str]
    ) -> BiotrainerInferenceResult:
        from biotrainer.training import BiotrainerModel
        from biocentral_api import SequenceData

        model_dir = PathProvider.get_model_dir(model_hash)
        out_file = model_dir / "out.yml"

        if not out_file.exists():
            raise FileNotFoundError(
                f"No cached model found for hash '{model_hash}'. "
                f"Expected output file at: {out_file}. "
                f"Train a model first or check the model hash."
            )

        model = BiotrainerModel.from_training_result(out_file)
        model_input = [
            SequenceData(seq_id=seq_id, seq=seq)
            for seq_id, seq in inference_data.items()
        ]
        result = model.predict(model_input=model_input)
        hash2id = {
            seq_record.get_hash(): seq_record.seq_id
            for seq_record in model_input
        }
        return result.replace_seq_ids(hash2id=hash2id)

    def project(
            self,
            embedder_name: str,
            method: str,
            sequence_data: Dict[str, str],
            projection_config: Dict[str, str],
    ) -> ProjectionResult:
        raise NotAvailableError(
            "Projection is only available in API mode. "
            "Use Biocentral(mode='api') to access this feature."
        )

    def predict(
            self, model_names: List[str], sequence_data: Dict[str, str]
    ) -> Dict[str, List[PredictionOutput]]:
        raise NotAvailableError(
            "Prediction from pre-trained server-hosted models is only available in API mode. "
            "Use Biocentral(mode='api') to access this feature."
        )

    def cluster(
            self, sequence_data: Dict[str, str], sequence_identity_threshold: float = 0.3
    ) -> Dict[str, List[str]]:
        from pymmseqs.commands import easy_cluster, easy_linclust
        # TODO Copied from the biocentral_server, logic should be centralized

        # Create a dedicated temporary directory for all MMseqs operations
        temp_dir = tempfile.mkdtemp(prefix="mmseqs_task_")

        try:
            temp_input_path = os.path.join(temp_dir, "input.fasta")
            temp_output_prefix = os.path.join(temp_dir, "mmseqs_out")

            # 1. Write sequence dictionary to temporary FASTA file
            with open(temp_input_path, "w") as temp_input:
                for seq_id, seq in sequence_data.items():
                    temp_input.write(f">{seq_id}\n{seq}\n")

            print("Running pymmseqs command from temporary FASTA file...")

            # 2. Determine algorithm automatically based on sequence count
            num_sequences = len(sequence_data)
            use_linclust = num_sequences > 50000  # TODO Set to a high value for experimental reasons

            if use_linclust:
                easy_linclust(
                    temp_input_path,
                    temp_output_prefix,
                    temp_dir,
                    min_seq_id=sequence_identity_threshold,
                )
            else:
                easy_cluster(
                    temp_input_path,
                    temp_output_prefix,
                    temp_dir,
                    min_seq_id=sequence_identity_threshold,
                )

            # 3. Parse the generated TSV file to map representatives to their cluster members
            tsv_file = f"{temp_output_prefix}_cluster.tsv"
            clustered_results: Dict[str, List[str]] = {}

            if not os.path.exists(tsv_file):
                raise FileNotFoundError(
                    "MMseqs2 did not generate the expected TSV cluster file."
                )

            with open(tsv_file, "r") as f:
                for line in f:
                    parts = line.strip().split("\t")
                    if len(parts) == 2:
                        rep_id, member_id = parts[0], parts[1]
                        if rep_id not in clustered_results:
                            clustered_results[rep_id] = []
                        clustered_results[rep_id].append(member_id)

            # Return the mapped cluster IDs
            return clustered_results

        finally:
            # 4. CLEANUP: Delete the entire temporary directory and its contents
            if os.path.exists(temp_dir):
                shutil.rmtree(temp_dir, ignore_errors=True)

    def perplexity(
            self, sequence_data: Dict[str, str], plm_name: str
    ) -> PerplexityResult:
        from biotrainer.bioengineer import BioEngineer
        from biotrainer_core.data_classes import ZeroShotMethod

        bioengineer = BioEngineer.from_name(name=plm_name, device=self._device)
        result_dict = {}

        supported_methods = bioengineer.model_wrapper.supported_methods()
        if ZeroShotMethod.PERPLEXITY in supported_methods:
            perplexity_method = ZeroShotMethod.PERPLEXITY
            for seq_id, seq in sequence_data.items():
                perplexity = bioengineer.model_wrapper._compute_perplexity(seq)
                result_dict[seq_id] = perplexity
        elif ZeroShotMethod.PSEUDOPERPLEXITY in supported_methods:
            perplexity_method = ZeroShotMethod.PSEUDOPERPLEXITY
            for seq_id, seq in sequence_data.items():
                pseudoperplexity = bioengineer.model_wrapper._compute_pseudoperplexity(seq)
                result_dict[seq_id] = pseudoperplexity
        else:
            raise ValueError(
                f"Neither {ZeroShotMethod.PERPLEXITY} nor "
                f"{ZeroShotMethod.PSEUDOPERPLEXITY} supported for model: {plm_name}!"
            )

        return PerplexityResult(
            method=perplexity_method,
            seq2perplexity=result_dict,
        )

    def analyze_proteins(
            self, sequence_data: Dict[str, str], plm_name: Optional[str] = None
    ) -> List[ProteinAnalysisResult]:
        raise NotAvailableError(
            "Protein analysis is only available in API mode. "
            "Use Biocentral(mode='api') to access this feature."
        )
