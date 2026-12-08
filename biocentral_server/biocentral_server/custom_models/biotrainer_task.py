import base64
from pathlib import Path
from copy import deepcopy
from biotrainer.training import BiotrainerModel
from typing import Any, Dict, Callable, Optional, List, Tuple
from biotrainer_core.data_classes import BiotrainerModelResult, SequenceData, Protocol

from ..server_management import (
    TaskInterface,
    TaskDTO,
    FileManager,
    FileContextManager,
    EmbeddingDatabaseFactory,
    TrainingDTOObserver,
    TaskStatus,
    DeviceService,
    PreEmbedMixin,
    BiocentralModelResult,
    BiotrainerCheckpoint,
    StorageFileType,
)
from ..utils import get_logger

logger = get_logger(__name__)


def _config_with_presets(config_dict: dict):
    presets = get_config_presets()
    for k, v in presets.items():
        config_dict[k] = v
    return config_dict


def get_config_presets():
    return {
        "device": str(DeviceService.train_device()),
        "cross_validation_config": {"method": "hold_out"},
        "save_split_ids": False,
        "sanity_check": True,
        "ignore_file_inconsistencies": False,
        "disable_pytorch_compile": False,
        "auto_resume": False,
        "external_writer": "none",
        # "pretrained_model": None, TODO Improve biotrainer checking to set this (mutual exclusive)
    }


class BiotrainerTask(TaskInterface, PreEmbedMixin):
    def __init__(
            self,
            user_id: str,
            model_path: Path,
            config_dict: dict,
            training_data: List[SequenceData],
    ):
        super().__init__()
        self.user_id = user_id
        self.model_path = model_path
        self.config_dict = _config_with_presets(config_dict)
        self.training_data = training_data

    def run_task(self, update_dto_callback: Callable) -> TaskDTO:
        protocol = Protocol.from_string(self.config_dict["protocol"])
        reduced = protocol in Protocol.using_per_sequence_embeddings()

        file_context_manager = FileContextManager()
        with file_context_manager.storage_write_dynamic() as storage_writer:
            biotrainer_out_path = storage_writer.temp_dir
            # Set output dirs to temp dir
            self.config_dict["output_dir"] = str(biotrainer_out_path)
            embedder_name = self.config_dict["embedder_name"]

            error_dto, embd_records = self._pre_embed_with_db(
                embedder_name=embedder_name,
                sequence_input=self.training_data,
                reduced=reduced,
                update_dto_callback=update_dto_callback,
            )
            if error_dto:
                return error_dto

            config = deepcopy(self.config_dict)

            custom_observer = TrainingDTOObserver(
                update_dto_callback=update_dto_callback
            )

            biotrainer_result = BiotrainerModel().train(
                config=config,
                input_data=embd_records,
                custom_output_observers=[custom_observer],
            )

            model_hash = biotrainer_result.derived_values.model_hash
            if model_hash is None:
                return TaskDTO.errored("Model hash not found after training!")

            # Save tmp dir to model hash directory
            new_path = self.model_path.parent
            storage_writer.set_file_path(file_path=new_path)
            logger.info(f"Saved trained model {model_hash} to {new_path}!")

        # Retrieve model files
        file_manager = FileManager(user_id=self.user_id)
        biotrainer_result_files = file_manager.get_biotrainer_result_files(model_hash=model_hash)
        logging_file = biotrainer_result_files.get(StorageFileType.BIOTRAINER_LOGGING, "")
        checkpoints = biotrainer_result_files.get(StorageFileType.BIOTRAINER_CHECKPOINT, [])
        onnx_checkpoint = biotrainer_result_files.get(StorageFileType.BIOTRAINER_ONNX_EXPORT, None)
        bc_model_result = BiocentralModelResult(model_result=biotrainer_result,
                                                logging_file=logging_file,
                                                checkpoints=checkpoints,
                                                onnx_checkpoint=onnx_checkpoint,
                                                )
        return TaskDTO(status=TaskStatus.FINISHED, biocentral_model_result=bc_model_result)

    def _pre_embed_with_db(
            self,
            embedder_name: str,
            sequence_input: List[SequenceData],
            reduced: bool,
            update_dto_callback: Optional[Callable] = None,
            custom_tokenizer_config: Optional[Dict[str, Any]] = None,
            seed: Optional[int] = None,
    ) -> Tuple[Optional[TaskDTO], List[SequenceData]]:
        if custom_tokenizer_config is None:
            custom_tokenizer_config = self.config_dict.get(
                "custom_tokenizer_config", None
            )

        error_dto, embeddings = super()._pre_embed_with_db(
            embedder_name=embedder_name,
            sequence_input=sequence_input,
            reduced=reduced,
            update_dto_callback=update_dto_callback,
            custom_tokenizer_config=custom_tokenizer_config,
        )

        if error_dto:
            return error_dto, []

        if ".onnx" in embedder_name:
            # TODO CHECK
            embeddings_db = EmbeddingDatabaseFactory().get_embeddings_db()
            hashed_embedder_name = embeddings_db.get_onnx_model_hash(embedder_name)
            self.config_dict["embedder_name"] = hashed_embedder_name
            self.config_dict.pop("custom_tokenizer_config")

        return None, embeddings


class BiotrainerTempTask(TaskInterface):
    """Task for training a model as a subtask in a temporary directory without saving the model

    Args:
        config_dict: Biotrainer configuration.
        training_data_with_embeddings: Input data of all sets, with embeddings.
        after_training: Called with the training result and the input data while the
            model's files still exist, as they are deleted with the temporary directory.
    """

    def __init__(
            self,
            config_dict: dict,
            training_data_with_embeddings: List[SequenceData],
            after_training: Optional[Callable[[BiotrainerModelResult, List[SequenceData]], None]] = None,
    ):
        super().__init__()
        self.config_dict = _config_with_presets(config_dict)
        self.training_data_with_embeddings = training_data_with_embeddings
        self.after_training = after_training

    def run_task(self, update_dto_callback: Callable) -> TaskDTO:
        file_context_manager = FileContextManager()
        with file_context_manager.temp_dir() as temp_dir:
            # Set output dirs to temp dir
            self.config_dict["output_dir"] = temp_dir
            config = deepcopy(self.config_dict)

            # No custom observer for temp task (not necessary for AL at the moment)
            biotrainer_result = BiotrainerModel().train(
                config=config,
                input_data=self.training_data_with_embeddings,
                write_to_file=False,
            )
            if self.after_training is not None:
                self.after_training(biotrainer_result, self.training_data_with_embeddings)
            checkpoints = [
                # Base64 text - JSON cannot carry bytes
                BiotrainerCheckpoint(name=path.name, checkpoint=base64.b64encode(path.read_bytes()))
                for path in Path(biotrainer_result.config["log_dir"]).iterdir()
                if path.is_file() and path.suffix != ".log"
            ]

        return TaskDTO(status=TaskStatus.FINISHED,
                       biocentral_model_result=BiocentralModelResult(model_result=biotrainer_result,
                                                                     logging_file="",
                                                                     checkpoints=checkpoints,
                                                                     onnx_checkpoint=None))
