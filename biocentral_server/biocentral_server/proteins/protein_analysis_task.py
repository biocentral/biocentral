from typing import Callable, Dict, List, Type, TypeVar

from biotrainer_core.data_classes import SequenceData

from .perplexity_task import PerplexityTask
from .protparam import calculate_protparam

from ..predict.multi_prediction_task import MultiPredictionTask
from ..predict.model_factory import PredictionModelFactory
from ..predict.models import BiocentralPredictionModel
from ..server_management import TaskInterface, TaskDTO, TaskStatus, UniProtStore, UniProtLookupError
from ..server_management.shared_endpoint_models import (
    PredictionOutput,
    ProteinAnalysisResult,
    PerResidueClassOutput,
    PerResidueValueOutput,
    PerSequenceClassOutput,
    SecondaryStructureResult,
    BindingResult, PerplexityResult, ProtParamResult, UniProtResult,
)
from ..utils import get_logger

logger = get_logger(__name__)

T = TypeVar("T")

DEFAULT_PERPLEXITY_PLM = "facebook/esm2_t6_8M_UR50D"  # TODO 650M


class ProteinAnalysisTask(TaskInterface):
    """
    Unified protein analysis: runs all prediction models (MultiPredictionTask)
    and the (pseudo)perplexity (PerplexityTask) and assembles the typed ProteinAnalysisResult.
    """

    def __init__(
            self,
            sequence_data: Dict[str, str],
            plm_name: str = DEFAULT_PERPLEXITY_PLM,
            batch_size: int = 1,
    ):
        self.sequence_data = sequence_data
        self.plm_name = plm_name
        self.batch_size = batch_size

    def _run_sub(self, subtask: TaskInterface, update_dto_callback: Callable) -> TaskDTO:
        last = None
        for dto in self.run_subtask(subtask):
            last = dto
            if dto.status == TaskStatus.RUNNING:
                update_dto_callback(dto)
        if last is None or last.status != TaskStatus.FINISHED:
            return last if last is not None else TaskDTO.errored("Subtask did not return a result!")
        return last

    def run_task(self, update_dto_callback: Callable) -> TaskDTO:
        update_dto_callback(TaskDTO(status=TaskStatus.RUNNING))

        # Fail fast: ground truth must be available for every sequence
        try:
            store = UniProtStore()
            uniprot_results = {seq_id: store.lookup(seq_id, seq) for seq_id, seq in self.sequence_data.items()}
        except UniProtLookupError as e:
            return TaskDTO.errored(f"Protein analysis failed during UniProt lookup: {e}")

        factory = PredictionModelFactory()
        models = factory.filter_models(model_names=[model for model in BiocentralPredictionModel
                                                    if model.value != "VespaG"])  # TODO Disabled for now
        sequence_input = [SequenceData(seq_id=seq_id, seq=seq) for seq_id, seq in self.sequence_data.items()]

        prediction_dto = self._run_sub(
            MultiPredictionTask(models=models, sequence_input=sequence_input, batch_size=self.batch_size),
            update_dto_callback,
        )
        if prediction_dto.status != TaskStatus.FINISHED or prediction_dto.predictions is None:
            return TaskDTO.errored(f"Protein analysis failed during prediction: {prediction_dto.error}")

        perplexity_dto = self._run_sub(
            PerplexityTask(sequence_data=self.sequence_data, plm_name=self.plm_name),
            update_dto_callback,
        )
        if perplexity_dto.status != TaskStatus.FINISHED or perplexity_dto.perplexity_result is None:
            return TaskDTO.errored(f"Protein analysis failed during perplexity calculation: {perplexity_dto.error}")

        protparam_result = {seq_id: calculate_protparam(sequence=sequence)
                            for seq_id, sequence in self.sequence_data.items()}

        try:
            result = self._assemble_result(
                predictions=prediction_dto.predictions,
                protparam_results=protparam_result,
                uniprot_results=uniprot_results,
                perplexity_results=perplexity_dto.perplexity_result,
            )
        except Exception as e:
            return TaskDTO.errored(f"Protein analysis result could not be assembled: {e}")
        return TaskDTO(status=TaskStatus.FINISHED, protein_analysis_results=result)

    def _assemble_result(self, predictions: Dict[str, List[PredictionOutput]],
                         protparam_results: Dict[str, ProtParamResult],
                         uniprot_results: Dict[str, UniProtResult],
                         perplexity_results: PerplexityResult) -> List[ProteinAnalysisResult]:
        return [
            self._assemble_single(
                seq_id=seq_id,
                sequence=sequence,
                outputs=predictions.get(seq_id, []),
                perplexity_result=PerplexityResult(method=perplexity_results.method,
                                                   seq2perplexity={seq_id: perplexity_results.seq2perplexity[seq_id]}),
                protparam_result=protparam_results[seq_id],
                uniprot_result=uniprot_results[seq_id],
            )
            for seq_id, sequence in self.sequence_data.items()
        ]

    @staticmethod
    def _assemble_single(
            seq_id: str,
            sequence: str,
            outputs: list[PredictionOutput],
            protparam_result: ProtParamResult,
            perplexity_result: PerplexityResult,
            uniprot_result: UniProtResult,
    ) -> ProteinAnalysisResult:
        by_name: Dict[str, PredictionOutput] = {}
        for output in outputs:
            if output.output.name in by_name:
                raise ValueError(f"Duplicate output '{output.output.name}' for sequence '{seq_id}'")
            by_name[output.output.name] = output

        def get_or_fail(name: str, output_type: Type[T]) -> T:
            output = by_name.get(name)
            if not isinstance(output, output_type):
                raise ValueError(
                    f"Missing or wrongly typed output '{name}' for sequence '{seq_id}' "
                    f"(expected {output_type.__name__}, got {type(output).__name__})"
                )
            return output

        return ProteinAnalysisResult(
            seq_id=seq_id,
            sequence=sequence,
            perplexity=perplexity_result,
            protparam=protparam_result,
            uniprot=uniprot_result,
            conservation=get_or_fail("conservation", PerResidueClassOutput),
            secondary_structure=SecondaryStructureResult(
                d3=get_or_fail("d3_Yhat", PerResidueClassOutput),
                d8=get_or_fail("d8_Yhat", PerResidueClassOutput),
            ),
            binding=BindingResult(
                metal=get_or_fail("metal", PerResidueClassOutput),
                nucleic=get_or_fail("nucleic", PerResidueClassOutput),
                small=get_or_fail("small", PerResidueClassOutput),
            ),
            disorder_seth=get_or_fail("disorder_chezod", PerResidueValueOutput),
            disorder_udonpred=get_or_fail("disorder_trizod", PerResidueValueOutput),
            membrane_tmbed=get_or_fail("trans_membrane", PerResidueClassOutput),
            membrane_light_attention=get_or_fail("membrane", PerSequenceClassOutput),
            subcellular_localization=get_or_fail("subcellular_localization", PerSequenceClassOutput),
            exotoxin=get_or_fail("exotoxin", PerSequenceClassOutput),
            #variant_effect_vespag=get_or_fail("variant_effect", MutationOutput),
        )
