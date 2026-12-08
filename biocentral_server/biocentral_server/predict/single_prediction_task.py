from typing import Callable, Dict, List
from biotrainer_core.data_classes import SequenceData, Protocol

from .models.base_model import BaseModel

from ..utils import get_logger
from ..server_management import (
    TaskInterface,
    TaskDTO,
    TaskStatus,
    PreEmbedMixin,
    PredictionCache,
)

logger = get_logger(__name__)


class SinglePredictionTask(TaskInterface, PreEmbedMixin):
    def __init__(self, model: BaseModel, sequence_input: List[SequenceData]):
        self.model = model
        self.model_metadata = model.get_metadata()
        self.sequence_input = sequence_input

    def _remap_predictions(self, predictions: Dict[str, List]):
        """Embeddings have seq_hash -> embedding, we need seq_id -> prediction"""
        seq_hash_to_ids = {}
        for sequence in self.sequence_input:
            seq_hash = sequence.get_hash()
            if seq_hash not in seq_hash_to_ids:
                seq_hash_to_ids[seq_hash] = []
            seq_hash_to_ids[seq_hash].append(sequence.seq_id)

        result = {}
        for seq_hash, seq_ids in seq_hash_to_ids.items():
            for seq_id in seq_ids:
                result[seq_id] = predictions[seq_hash]

        if len(self.sequence_input) != len(result):
            logger.warn(
                f"Encountered different number of input and result predictions: "
                f"{len(self.sequence_input)}, {len(result)}"
            )
        return result

    def _model_cache_key(self) -> str:
        # Metadata fingerprint: output definitions / protocol / embedder changes invalidate old entries
        return PredictionCache.model_key(
            self.model_metadata.name.name,
            self.model_metadata.model_dump_json(),
        )

    def run_task(self, update_dto_callback: Callable) -> TaskDTO:
        # Read existing predictions from cache
        cache_key = self._model_cache_key()
        output_metadata = {o.name: o for o in self.model_metadata.outputs}
        try:
            cache = PredictionCache.get_instance()
            cached = cache.get_predictions(
                hashes=[s.get_hash() for s in self.sequence_input],
                model_key=cache_key,
                output_metadata=output_metadata,
            )
        except Exception as e:
            logger.error(f"Prediction cache unavailable: {e}")
            cache, cached = None, {}

        # Predict sequences not found in database cache
        full_input = self.sequence_input
        self.sequence_input = [s for s in full_input if s.get_hash() not in cached]
        logger.info(
            f"Prediction cache: {len(cached)} hashes cached, {len(self.sequence_input)} sequences to predict"
        )
        try:
            if not self.sequence_input:
                new_predictions = {}
            else:
                dto = self._predict_uncached(update_dto_callback)
                if dto.status != TaskStatus.FINISHED:
                    return dto
                new_predictions = dto.predictions
        finally:
            self.sequence_input = full_input

        # Store new predictions in cache
        if cache is not None and self.sequence_input:
            # new_predictions is keyed by seq_id, cache by hash
            id2hash = {s.seq_id: s.get_hash() for s in full_input}
            cache.set_predictions(
                {id2hash[i]: p for i, p in new_predictions.items() if i in id2hash},
                model_key=cache_key,
            )

        # Return all predictions
        predictions = dict(new_predictions or {})
        for sequence in full_input:
            if sequence.seq_id not in predictions:
                predictions[sequence.seq_id] = cached[sequence.get_hash()]
        return TaskDTO(status=TaskStatus.FINISHED, predictions=predictions)

    def _predict_uncached(self, update_dto_callback: Callable) -> TaskDTO:
        reduced = (
            True
            if self.model_metadata.protocol in Protocol.using_per_sequence_embeddings()
            else False
        )
        error_dto, embed_records = self._pre_embed_with_db(
            embedder_name=self.model_metadata.embedder,
            sequence_input=self.sequence_input,
            reduced=reduced,
            update_dto_callback=update_dto_callback,
        )
        if error_dto:
            return error_dto

        embeddings = {
            embd_record.get_hash(): embd_record.embedding
            for embd_record in embed_records
        }
        predictions = self.model.predict(
            sequences={
                seq_record.get_hash(): seq_record.seq
                for seq_record in self.sequence_input
            },
            embeddings=embeddings,
        )
        predictions = self._remap_predictions(predictions=predictions)
        return TaskDTO(status=TaskStatus.FINISHED, predictions=predictions)
