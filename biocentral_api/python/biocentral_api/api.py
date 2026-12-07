from __future__ import annotations

import time
import warnings
import urllib.parse
import urllib.request

from pathlib import Path
from pydantic import BaseModel, Field
from biotrainer_core.input_files import read_FASTA
from typing import Optional, List, Dict, Any, Tuple, Union, Iterable

from ._generated.models import (
    BiotrainerModelResult,
    BiotrainerInferenceResult,
    PerplexityResult,
    ProteinAnalysisResult,
)
from .prediction_output import PredictionOutput
from ._generated import (
    ApiClient,
    Configuration,
    TaxonomyItem,
    SequenceData,
    DefaultApi,
    ActiveLearningScreeningCampaignConfig,
    ActiveLearningScreeningIterationConfig,
    ActiveLearningIterationResult,
    ActiveLearningScreeningSimulationConfig,
    ActiveLearningEngineeringSimulationConfig,
    ActiveLearningEngineeringIterationConfig,
    ActiveLearningEngineeringCampaignConfig,
    ActiveLearningScreeningSimulationResult,
    BiocentralPredictionModel,
    CommonEmbedder,
    Protocol,
    ProjectionResult,
    BiocentralServiceStats,
    BiocentralServiceApi,
    ZeroShotMethod,
)
from .clients import (
    BiocentralServerTask,
    EmbeddingsClient,
    ProteinsClient,
    CustomModelsClient,
    PredictClient,
    ActiveLearningClient,
    EmbeddingsResult,
)


class _BiocentralAPIHealth(BaseModel):
    url: str = Field(description="The URL of the biocentral server.")
    healthy: bool = Field(
        description="Indicates whether the biocentral server is healthy."
    )
    version: Optional[str] = Field(
        default=None, description="The version of the biocentral server."
    )


class BiocentralAPI:
    """
    High-level Python API for programmatic use (e.g., notebooks).
    """

    DEFAULT_LOCAL_URL = "http://localhost:9540"
    API_URL = "https://biocentral.rostlab.org"
    MIN_API_VERSION = "2.0.0"
    MAX_API_VERSION = "3.0.0"
    RECOMMENDED_MAX_SEQUENCE_LENGTH = 1024

    def __init__(
            self,
            api_token: Optional[str] = None,
            fixed_server_url: Optional[str] = None,
            local_only: bool = False,
    ):
        self.api_token = api_token or ""

        # Candidate URLs: either the provided one or a reasonable local default
        self._url_health_status: List[_BiocentralAPIHealth] = []
        if fixed_server_url:
            normalized = self._normalize_url(fixed_server_url)
            if local_only and not self._is_local_url(normalized):
                raise ValueError(
                    "Using local_only=True with a non-local server_url is not allowed"
                )
            self._url_health_status.append(
                _BiocentralAPIHealth(url=normalized, healthy=False)
            )
        else:
            if not local_only:
                self._url_health_status.append(
                    _BiocentralAPIHealth(url=self.API_URL, healthy=False)
                )

            self._url_health_status.append(
                _BiocentralAPIHealth(url=self.DEFAULT_LOCAL_URL, healthy=False)
            )

        self._health_checked = False

    def _create_api_client(self) -> ApiClient:
        """Create an ApiClient bound to the currently selected base URL, including auth headers if provided."""
        cfg = self._make_configuration(self._get_base_url())
        # Attach API token via default headers if present
        if self.api_token and self.api_token != "":
            api_client = ApiClient(
                cfg,
                header_name="Authorization",
                header_value=f"Bearer {self.api_token}",
            )
        else:
            api_client = ApiClient(cfg)
        return api_client

    @staticmethod
    def _make_configuration(url: str) -> Configuration:
        """Configuration for *url*, with the proxy wired from the environment.
        Proxy config is now done in the openapi generator directly.
        """
        cfg = Configuration(host=url)
        return cfg

    # ----------------------- URL + Health utilities -----------------------
    @staticmethod
    def _normalize_url(url: str) -> str:
        if not url:
            return BiocentralAPI.DEFAULT_LOCAL_URL
        parsed = urllib.parse.urlparse(url if "://" in url else f"http://{url}")
        # strip trailing slashes
        netloc = parsed.netloc or parsed.path
        scheme = parsed.scheme or "http"
        normalized = f"{scheme}://{netloc}"
        return normalized.rstrip("/")

    @staticmethod
    def _is_local_url(url: str) -> bool:
        return any(h in url for h in ["localhost", "127.0.0.1"])

    def _get_base_url(self) -> str:
        # Health-check once before choosing, so a caller that never called
        # wait_until_healthy() does not silently fall through to the first
        # candidate -- which is the hosted server, not the local one.
        # Skipped for a single candidate, where the outcome cannot change.
        if not self._health_checked and len(self._url_health_status) > 1:
            self._update_health_status()

        # Prefer first healthy URL if any, otherwise first candidate
        base_url = self._url_health_status[0].url
        for url_health in self._url_health_status:
            if self._is_local_url(url_health.url) and url_health.healthy:
                # Always prefer local URLs over remote ones
                return url_health.url
            if url_health.healthy:
                base_url = url_health.url
        return base_url

    def get_health_status(self) -> List[Tuple[str, bool, str]]:
        return [
            (
                api_health_status.url,
                api_health_status.healthy,
                api_health_status.version,
            )
            for api_health_status in self._url_health_status
        ]

    def _update_health_status(
            self, request_timeout: float = 2.0
    ) -> List[_BiocentralAPIHealth]:
        updated: List[_BiocentralAPIHealth] = []
        for api_health_status in self._url_health_status:
            updated_health_status = self._health_check(
                api_health_status.url, timeout=request_timeout
            )
            updated.append(updated_health_status)
        self._url_health_status = updated
        self._health_checked = True
        return self._url_health_status

    @staticmethod
    def _health_check(url: str, timeout: float = 2.0) -> _BiocentralAPIHealth:
        try:
            configuration = BiocentralAPI._make_configuration(url)
            with ApiClient(configuration) as api_client:
                default_api = DefaultApi(api_client)
                resp = default_api.health_check_health_get_with_http_info(
                    _request_timeout=timeout
                )
                if (resp.status_code or 404) == 200:
                    server_version = resp.data["version"]
                    server_major_version = server_version.split(".")[0]
                    min_major_version = BiocentralAPI.MIN_API_VERSION.split(".")[0]
                    max_major_version = BiocentralAPI.MAX_API_VERSION.split(".")[0]
                    if min_major_version <= server_major_version < max_major_version:
                        return _BiocentralAPIHealth(
                            url=url, healthy=True, version=server_version
                        )
                return _BiocentralAPIHealth(url=url, healthy=False)
        except Exception:
            return _BiocentralAPIHealth(url=url, healthy=False)

    def wait_until_healthy(
            self, max_wait_seconds: float = 30.0, poll_interval: float = 1.0
    ) -> BiocentralAPI:
        """Poll the candidate URLs until a healthy one is found or timeout.

        Returns the selected base URL if found; raises TimeoutError otherwise.
        """
        deadline = time.time() + max_wait_seconds
        while time.time() < deadline:
            status = self._update_health_status()
            healthy_candidates = [
                api_health_status
                for api_health_status in status
                if api_health_status.healthy
            ]
            if len(healthy_candidates) > 0:
                print("Found healthy biocentral servers at:")
                for candidate in healthy_candidates:
                    print(f"  {candidate.url} - v{candidate.version}")
                return self
            time.sleep(poll_interval)
        raise TimeoutError("No healthy biocentral service became available in time")

    def service_stats(self) -> BiocentralServiceStats:
        with self._create_api_client() as api_client:
            service_client = BiocentralServiceApi(api_client)
            stats_response = service_client.stats_api_v1_biocentral_service_stats_get()
            return stats_response.service_stats

    @staticmethod
    def _get_max_sequence_input_restriction(
            embedder: Optional[Union[str, CommonEmbedder]],
    ) -> int:
        n_default = 1000
        n_baseline = 50000
        n_clustering = 100000

        if embedder is None:
            return n_clustering

        baseline_embedders = [
            CommonEmbedder.LENGTH_EMBEDDER,
            CommonEmbedder.ONE_HOT_ENCODING,
            CommonEmbedder.RANDOM_EMBEDDER,
            CommonEmbedder.BLOSUM62,
            CommonEmbedder.AAOntology,
        ]

        if embedder in baseline_embedders:
            return n_baseline
        return n_default

    @staticmethod
    def _handle_sequence_input(
            sequence_data: Union[str, Dict[str, str], List[SequenceData]],
            embedder_name: Optional[Union[str, CommonEmbedder]],
    ) -> List[SequenceData]:
        if isinstance(sequence_data, str):
            fasta_path = Path(sequence_data)
            if not fasta_path.exists():
                raise ValueError(f"Fasta file not found at path: {fasta_path}")
            sequence_data = read_FASTA(fasta_path)
        elif isinstance(sequence_data, dict):
            sequence_data = [
                SequenceData(seq_id=k, seq=v) for k, v in sequence_data.items()
            ]

        if not isinstance(sequence_data, list):
            raise ValueError(
                "Sequence data must be a string, dictionary, or list of SequenceData objects."
            )

        if len(sequence_data) == 0:
            raise ValueError("No sequence data provided.")

        first_seq_dat = sequence_data[0]
        if not isinstance(first_seq_dat, SequenceData):
            raise ValueError(
                "Sequence data must be a string, dictionary, or list of SequenceData objects."
            )

        max_seq_input = BiocentralAPI._get_max_sequence_input_restriction(embedder_name)
        if len(sequence_data) > max_seq_input:
            raise ValueError(
                f"Maximum number of sequences per request is {max_seq_input}. "
                f"Please provide batches of {max_seq_input} sequences at a time. "
                f"Automated batching is planned for a future release, but not supported yet."
            )
        sequences = [seq.seq for seq in sequence_data]
        if len(sequences) != len(set(sequences)):
            raise ValueError(
                "Duplicate sequences provided. Please make sure to provide unique sequences."
            )
        BiocentralAPI._check_sequence_lengths(sequences)
        return sequence_data

    @staticmethod
    def _check_sequence_lengths(seqs: Iterable[str]) -> None:
        n_overlong_seqs = 0
        for seq in seqs:
            if len(seq) == 0:
                raise ValueError(
                    "Found an empty sequence in submitted sequences! "
                    "Please provide non-empty sequences."
                )
            if len(seq) > BiocentralAPI.RECOMMENDED_MAX_SEQUENCE_LENGTH:
                n_overlong_seqs += 1
        if n_overlong_seqs > 0:
            warnings.warn(
                f"{n_overlong_seqs} sequences are longer than the recommended "
                f"amount of {BiocentralAPI.RECOMMENDED_MAX_SEQUENCE_LENGTH} amino acids!\n"
                f"Embeddings will still be computed, but might not be as reliable for these sequences.",
                stacklevel=3,
            )

    def embed(
            self,
            embedder_name: Union[str, CommonEmbedder],
            sequence_data: Union[str, Dict[str, str], List[SequenceData]],
            reduce: Optional[bool] = True,
            use_half_precision: Optional[bool] = False,
    ) -> BiocentralServerTask[EmbeddingsResult]:
        """
        Generates embeddings for the given sequence data using the specified embedder.

        :param embedder_name: The name of the embedder to be used for generating embeddings.
            Can be any valid huggingface string identifier or a CommonEmbedder enum value.
            Examples: "one_hot_encoding", "Rostlab/prot_t5_xl_uniref50", "random_embedder"
        :param sequence_data: A dictionary containing the sequence data, a list of SequenceData objects
            or a path to a fasta file for which embeddings should be calculated.
            Must have at least one and maximum 1,000 sequences.
        :param reduce: Specifies whether the embeddings should be reduced to per-sequence or not. Defaults to True.
        :param use_half_precision: Indicates whether half-precision should be used for embeddings to
            minimize memory usage. Defaults to False.
        :return: Returns a BiocentralServerTask object that can be run to retrieve the embeddings.
        """
        sequence_data = self._handle_sequence_input(sequence_data, embedder_name)
        sequence_data_dict = {
            seq_data.seq_id: seq_data.seq for seq_data in sequence_data
        }

        if isinstance(embedder_name, CommonEmbedder):
            embedder_name = embedder_name.value

        embeddings_client = EmbeddingsClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = embeddings_client.embed(
                api_client,
                embedder_name,
                reduce,
                sequence_data_dict,
                use_half_precision,
            )
            return biocentral_server_task

    def project(
            self,
            embedder_name: Union[str, CommonEmbedder],
            method: str,
            sequence_data: Union[str, Dict[str, str], List[SequenceData]],
            projection_config: Dict[str, str],
    ) -> BiocentralServerTask[ProjectionResult]:
        sequence_data = self._handle_sequence_input(sequence_data, embedder_name)
        sequence_data_dict = {
            seq_data.seq_id: seq_data.seq for seq_data in sequence_data
        }

        embeddings_client = EmbeddingsClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = embeddings_client.project(
                api_client, embedder_name, method, sequence_data_dict, projection_config
            )
            return biocentral_server_task

    def taxonomy(self, taxonomy_ids: List[int]) -> Optional[List[TaxonomyItem]]:
        """
        Retrieve taxonomy information based on a list of taxonomy identifiers.

        This function retrieves taxonomy data for
        the specified taxonomy identifiers (e.g. scientific name and family).

        :param taxonomy_ids: List of taxonomy identifiers to query.
        :return: List of TaxonomyItems corresponding to the provided taxonomy identifiers, or None if request failed.
        """
        if len(taxonomy_ids) == 0:
            raise ValueError("No taxonomy identifiers provided.")

        proteins_client = ProteinsClient()
        with self._create_api_client() as api_client:
            taxonomy_data = proteins_client.taxonomy(api_client, taxonomy_ids)
            return taxonomy_data

    def cluster(
            self, sequence_data: Dict[str, str], sequence_identity_threshold: float = 0.3
    ) -> BiocentralServerTask[Dict[str, List[str]]]:
        """
        Clusters the provided sequences using pymmseqs on the biocentral server.

        :param sequence_data: A dictionary of sequence identifiers and sequences to be clustered.
        :param sequence_identity_threshold: The threshold for sequence identity used during clustering.
        """
        sequence_data = self._handle_sequence_input(sequence_data, embedder_name=None)
        sequence_data_dict = {
            seq_data.seq_id: seq_data.seq for seq_data in sequence_data
        }
        proteins_client = ProteinsClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = proteins_client.cluster(
                api_client, sequence_data_dict, sequence_identity_threshold
            )
            return biocentral_server_task

    def train(
            self, config: Dict[str, Any], training_data: List[SequenceData]
    ) -> BiocentralServerTask[BiotrainerModelResult]:
        """
        Trains a deep learning model using the provided configuration and training data via biotrainer.

        This method initializes a custom models client and uses an API client to invoke
        the training process with the specified configuration and training data. The task
        of training is executed on the biocentral server.

        :param config: The configuration settings for the model to be trained.
            This dictionary defines the parameters necessary for training the model.
        :param training_data: A list of sequence training data used for training the model.
            The data must conform to required input specifications for the server.
        :return: A task representing the training operation on the biocentral server.
            The return value includes task-related information required for monitoring
            or tracking the training progress.
        """
        if len(config) == 0:
            raise ValueError("No configuration provided.")
        if len(training_data) == 0:
            raise ValueError("No training data provided.")
        if not isinstance(training_data, list):
            raise ValueError("Training data must be a list.")
        BiocentralAPI._check_sequence_lengths(
            [train_data_point.seq for train_data_point in training_data]
        )

        if "embedder_name" in config:
            embedder_name = config["embedder_name"]
            if isinstance(embedder_name, CommonEmbedder):
                config["embedder_name"] = embedder_name.value
        else:
            raise ValueError("No embedder name provided in configuration.")

        if "protocol" in config:
            protocol = config["protocol"]
            if isinstance(protocol, Protocol):
                config["protocol"] = protocol.value
        else:
            raise ValueError("No training protocol provided in configuration.")

        custom_models_client = CustomModelsClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = custom_models_client.train(
                api_client, config, training_data
            )
            return biocentral_server_task

    def inference(
            self, model_hash: str, inference_data: Dict[str, str]
    ) -> BiocentralServerTask[BiotrainerInferenceResult]:
        """
        Run inference on a model trained via biocentral_server using given input data.

        This method facilitates executing an inference pipeline using a predefined
        model identified by its hash and specific input data. It initializes a
        custom models client and uses the API configuration to execute the inference
        call. The resulting server task is returned to the caller.

        :param model_hash: Unique identifier for the model to be used for inference.
        :param inference_data: A dictionary containing sequence data to be used for inference.
        :return: The task object from the server representing the result of the inference process.
        """
        if len(model_hash) == 0:
            raise ValueError("No valid model hash provided.")
        if len(inference_data) == 0:
            raise ValueError("No inference data provided.")
        sequences = list(inference_data.values())
        if len(sequences) != len(set(sequences)):
            raise ValueError(
                "Duplicate sequences provided. Please make sure to provide unique sequences."
            )
        if not isinstance(inference_data, dict):
            raise ValueError("Inference data must be a dictionary.")
        BiocentralAPI._check_sequence_lengths(sequences)

        custom_models_client = CustomModelsClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = custom_models_client.inference(
                api_client, model_hash, inference_data
            )
            return biocentral_server_task

    def predict(
            self,
            model_names: List[BiocentralPredictionModel],
            sequence_data: Dict[str, str],
    ) -> BiocentralServerTask[Dict[str, List[PredictionOutput]]]:
        """
        Provides functionality to predict results based on specified pre-trained model names and sequence data.

        In contrast to the inference method, this method uses pre-defined models instead of
        user-defined and user-trained models.

        :param model_names: List of biocentral prediction model names from which predictions should be created.
        :param sequence_data: Dictionary containing sequence data for prediction, where keys represent identifiers
            and values represent the sequences.
        """
        if len(model_names) == 0:
            raise ValueError("No valid model names provided.")
        invalid_model_names = [
            model_name
            for model_name in model_names
            if len(model_name) == 0
               or model_name not in BiocentralPredictionModel.__members__.values()
        ]
        if len(invalid_model_names) > 0:
            raise ValueError(f"Invalid model names provided: {invalid_model_names}")
        if len(sequence_data) == 0:
            raise ValueError("No prediction data provided.")
        if not isinstance(sequence_data, dict):
            raise ValueError("Prediction data must be a dictionary.")
        sequences = list(sequence_data.values())
        if len(sequences) != len(set(sequences)):
            raise ValueError(
                "Duplicate sequences provided. Please make sure to provide unique sequences."
            )
        BiocentralAPI._check_sequence_lengths(sequences)

        predict_client = PredictClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = predict_client.predict(
                api_client, model_names, sequence_data
            )
            return biocentral_server_task

    def al_screening_iteration(
            self,
            campaign_config: ActiveLearningScreeningCampaignConfig,
            iteration_config: ActiveLearningScreeningIterationConfig,
    ) -> BiocentralServerTask[ActiveLearningIterationResult]:
        if len(iteration_config.iteration_data) < 2:
            raise ValueError(
                "Not enough data provided for an active learning iteration."
            )
        BiocentralAPI._check_sequence_lengths(
            [
                iteration_data_point.seq
                for iteration_data_point in iteration_config.iteration_data
            ]
        )

        active_learning_client = ActiveLearningClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = active_learning_client.al_screening_iteration(
                api_client, campaign_config, iteration_config
            )
            return biocentral_server_task

    def al_engineering_iteration(
            self,
            campaign_config: ActiveLearningEngineeringCampaignConfig,
            iteration_config: ActiveLearningEngineeringIterationConfig,
    ) -> BiocentralServerTask[ActiveLearningIterationResult]:
        BiocentralAPI._check_sequence_lengths(
            [
                iteration_data_point.seq
                for iteration_data_point in iteration_config.training_data
            ]
        )

        active_learning_client = ActiveLearningClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = active_learning_client.al_engineering_iteration(
                api_client, campaign_config, iteration_config
            )
            return biocentral_server_task

    def al_screening_simulation(
            self,
            campaign_config: ActiveLearningScreeningCampaignConfig,
            simulation_config: ActiveLearningScreeningSimulationConfig,
    ) -> BiocentralServerTask[ActiveLearningScreeningSimulationResult]:
        if len(simulation_config.simulation_data) < 2:
            raise ValueError(
                "Not enough data provided for an active learning simulation."
            )
        BiocentralAPI._check_sequence_lengths(
            [
                simulation_data_point.seq
                for simulation_data_point in simulation_config.simulation_data
            ]
        )

        active_learning_client = ActiveLearningClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = active_learning_client.al_screening_simulation(
                api_client, campaign_config, simulation_config
            )
            return biocentral_server_task

    def al_engineering_simulation(
        self,
        campaign_config: ActiveLearningEngineeringCampaignConfig,
        simulation_config: ActiveLearningEngineeringSimulationConfig,
    ) -> BiocentralServerTask[ActiveLearningScreeningSimulationResult]:
        """Simulate an engineering campaign over a labelled landscape.

        Each iteration scores a sample of unlabelled landscape variants through the
        engineering pipeline, so features such as delta embeddings apply.
        """
        if len(simulation_config.simulation_data) < 2:
            raise ValueError(
                "Not enough data provided for an active learning simulation."
            )
        BiocentralAPI._check_sequence_lengths(
            [
                simulation_data_point.seq
                for simulation_data_point in simulation_config.simulation_data
            ]
        )

        active_learning_client = ActiveLearningClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = active_learning_client.al_engineering_simulation(
                api_client, campaign_config, simulation_config
            )
            return biocentral_server_task

    def perplexity(
            self,
            sequence_data: Union[str, Dict[str, str], List[SequenceData]],
            plm_name: str,
    ) -> BiocentralServerTask[PerplexityResult]:
        """Compute (pseudo)perplexity for a given sequence using a given PLM."""
        sequence_data = self._handle_sequence_input(sequence_data, embedder_name=None)
        sequence_data_dict = {
            seq_data.seq_id: seq_data.seq for seq_data in sequence_data
        }
        proteins_client = ProteinsClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = proteins_client.perplexity(
                api_client, sequence_data_dict, plm_name
            )
            return biocentral_server_task

    def analyze_proteins(
            self,
            sequence_data: Union[str, Dict[str, str], List[SequenceData]],
            plm_name: Optional[str] = None,
    ) -> BiocentralServerTask[List[ProteinAnalysisResult]]:
        """Run the unified protein analysis (all prediction models, perplexity and ProtParam properties).

        Returns one ProteinAnalysisResult per sequence. If no plm_name is given, the server default
        (ESM-2 650M) is used for the perplexity calculation.
        """
        sequence_data = self._handle_sequence_input(sequence_data, embedder_name=None)
        sequence_data_dict = {
            seq_data.seq_id: seq_data.seq for seq_data in sequence_data
        }
        proteins_client = ProteinsClient()
        with self._create_api_client() as api_client:
            biocentral_server_task = proteins_client.analyze(
                api_client, sequence_data_dict, plm_name
            )
            return biocentral_server_task
