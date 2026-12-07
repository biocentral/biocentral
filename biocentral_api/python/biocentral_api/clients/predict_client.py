from tqdm.auto import tqdm
from typing import Dict, List

from .client_interface import ClientInterface
from .tasks import BiocentralServerTask, DTOHandler

from ..utils import calculate_sequence_hash
from .._generated import (
    ApiClient,
    PredictionRequest,
    PredictionApi,
    TaskStatus,
    TaskDTO,
    BiocentralPredictionModel,
)
from ..prediction_output import PredictionOutput


class _PredictDTOHandler(DTOHandler):
    def __init__(self, hash2id: Dict[str, str]):
        self.hash2id = hash2id

    def handle_result(self, dtos: List[TaskDTO]):
        for dto in dtos:
            status = dto.status
            if status == TaskStatus.FINISHED:
                if dto.predictions is None:
                    return None
                # Unwrap the generated oneOf wrapper into the concrete typed outputs
                return {
                    seq_id: [output.actual_instance for output in outputs]
                    for seq_id, outputs in dto.predictions.items()
                }

        return None

    def update_tqdm(self, dtos: List[TaskDTO], pbar: tqdm) -> tqdm:
        for dto in dtos:
            status = dto.status
            match status:
                case TaskStatus.PENDING:
                    pbar.set_description("Waiting for prediction task to start..")
                case TaskStatus.RUNNING:
                    pbar.set_description("Predicting..")
                case TaskStatus.FINISHED:
                    pbar.set_description("Finished predictions!")
                    break
                case TaskStatus.FAILED:
                    pbar.set_description("Predictions failed!")
                    break
        return pbar

    def get_tqdm_initial_description(self) -> str:
        return f"Running predictions for {len(self.hash2id)} sequence(s).."


class PredictClient(ClientInterface):
    def predict(
            self,
            api_client: ApiClient,
            model_names: List[BiocentralPredictionModel],
            sequence_data: Dict[str, str],
    ) -> BiocentralServerTask[Dict[str, List[PredictionOutput]]]:
        assert len(sequence_data) > 0, "No sequences provided"
        assert len(sequence_data.values()) == len(
            set(sequence_data.values())
        ), "Duplicate sequences provided"

        hash2id = {
            calculate_sequence_hash(seq): seq_id
            for seq_id, seq in sequence_data.items()
        }

        prediction_request = PredictionRequest(
            model_names=model_names, sequence_input=sequence_data
        )
        api_instance = PredictionApi(api_client)
        task_id = self._submit_task(
            endpoint_caller=lambda: api_instance.predict_api_v1_prediction_service_predict_post(
                prediction_request
            )
        )

        predict_dto_handler = _PredictDTOHandler(hash2id)
        biocentral_server_task = BiocentralServerTask(
            task_id=task_id, api_client=api_client, dto_handler=predict_dto_handler
        )
        return biocentral_server_task
