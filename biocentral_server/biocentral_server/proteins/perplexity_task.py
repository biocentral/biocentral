from typing import Callable, Dict
from biotrainer.bioengineer import BioEngineer
from biotrainer_core.data_classes import ZeroShotMethod
from biotrainer_core.functions.hashing import calculate_sequence_hash
from ..server_management import TaskInterface, TaskDTO, TaskStatus, PredictionCache
from ..server_management.shared_endpoint_models import PerplexityResult
from ..utils import get_logger

logger = get_logger(__name__)


class PerplexityTask(TaskInterface):
    """
    Task to compute (pseudo)perplexity of a given set of sequences.
    """

    def __init__(
            self,
            sequence_data: Dict[str, str],
            plm_name: str,
    ):
        self.sequence_data = sequence_data
        self.plm_name = plm_name

    def run_task(self, update_dto_callback: Callable) -> TaskDTO:
        update_dto_callback(TaskDTO(status=TaskStatus.RUNNING))
        seq_hashes = {seq_id: calculate_sequence_hash(seq) for seq_id, seq in self.sequence_data.items()}
        try:
            cache = PredictionCache.get_instance()
            cached = cache.get_perplexities(seq_hashes.values(), self.plm_name)
        except Exception as e:
            logger.error(f"Prediction cache unavailable: {e}")
            cache, cached = None, {}

        # Cache is only valid if all hits were computed with the same method
        cached_methods = {entry["method"] for entry in cached.values()}
        if len(cached_methods) > 1:
            cached, cached_methods = {}, set()

        todo = {i: s for i, s in self.sequence_data.items() if seq_hashes[i] not in cached}
        logger.info(f"Found {len(cached)} cached perplexities, {len(todo)} to compute")
        result_dict = {
            seq_id: float(cached[h]["value"]) for seq_id, h in seq_hashes.items() if h in cached
        }
        if len(todo) == 0:
            return TaskDTO(status=TaskStatus.FINISHED,
                           perplexity_result=PerplexityResult(method=ZeroShotMethod(cached_methods.pop()),
                                                              seq2perplexity=result_dict))

        bioengineer = BioEngineer.from_name(self.plm_name)

        supported_methods = bioengineer.model_wrapper.supported_methods()
        new_values = {}
        if ZeroShotMethod.PERPLEXITY in supported_methods:
            perplexity_method = ZeroShotMethod.PERPLEXITY
            for seq_id, seq in todo.items():
                new_values[seq_id] = bioengineer.model_wrapper._compute_perplexity(seq)
        elif ZeroShotMethod.PSEUDOPERPLEXITY in supported_methods:
            perplexity_method = ZeroShotMethod.PSEUDOPERPLEXITY
            for seq_id, seq in todo.items():
                new_values[seq_id] = bioengineer.model_wrapper._compute_pseudoperplexity(seq)
        else:
            return TaskDTO.errored(error=f"Neither {ZeroShotMethod.PERPLEXITY} nor "
                                         f"{ZeroShotMethod.PSEUDOPERPLEXITY} supported for model: {self.plm_name}!")

        result_dict.update(new_values)
        if cache is not None:
            cache.set_perplexities({seq_hashes[i]: v for i, v in new_values.items()},
                                   self.plm_name, perplexity_method.value)

        return TaskDTO(status=TaskStatus.FINISHED, perplexity_result=PerplexityResult(method=perplexity_method,
                                                                                      seq2perplexity=result_dict))
