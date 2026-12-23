"""High-level MCP tools wrapping the Biocentral facade.

Each tool mirrors a public method of ``biocentral.Biocentral``
(``biocentral_python/biocentral/biocentral.py``) — the unified, user-facing
entry point of the biocentral Python ecosystem. The facade already handles
input normalization (sequence dicts, FASTA paths, ``SequenceData`` lists),
asynchronous server task polling, and typed results, so agents receive
synchronous, result-returning tools instead of raw HTTP endpoints.

Tools only cover functionality that exists on the facade. Server-only
endpoints (active learning, low-level task control, ...) are intentionally
not exposed; they can be added later as a low-level escape hatch.
"""

from __future__ import annotations

import asyncio
import contextlib
import logging
import sys
from dataclasses import asdict, is_dataclass
from pathlib import Path
from typing import Any, Awaitable, Callable

logger = logging.getLogger(__name__)

import numpy as np
from pydantic import BaseModel

from biocentral import Biocentral
from biocentral_api import BiocentralAPI
from biocentral_api.clients import EmbeddingsResult

from .config import McpConfig

# Tools that can run for minutes to hours (model training, large-scale
# inference). When ``confirm_long_tasks`` is enabled, the server asks for
# user confirmation via MCP elicitation before executing them.
LONG_RUNNING_TOOLS = {"train", "inference"}

# Shared input schema for sequence data: the facade accepts a dict of
# {sequence_id: sequence} or a path to a FASTA file.
SEQUENCE_DATA_SCHEMA: dict[str, Any] = {
    "anyOf": [
        {
            "type": "object",
            "additionalProperties": {"type": "string"},
            "description": 'Map of sequence ID to amino acid sequence, e.g. {"seq1": "MKTL"}.',
        },
        {
            "type": "string",
            "description": (
                "Path to a FASTA file. Only usable when the agent and the MCP server "
                "share a filesystem (e.g. stdio transport on the same machine)."
            ),
        },
    ]
}


def _obj_schema(description: str) -> dict[str, Any]:
    return {"type": "object", "additionalProperties": True, "description": description}


# Tool definitions: name, description (adapted from the facade docstrings),
# and JSON input schema matching the facade method signatures.
TOOL_DEFINITIONS: list[dict[str, Any]] = [
    {
        "name": "embed",
        "description": (
            "Compute embeddings for protein sequences using a protein language model. "
            "Returns a mapping of sequence IDs to embedding vectors."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "embedder_name": {
                    "type": "string",
                    "description": 'Embedder identifier, e.g. "Rostlab/prot_t5_xl_uniref50" or "one_hot_encoding".',
                },
                "sequence_data": SEQUENCE_DATA_SCHEMA,
                "reduce": {
                    "type": "boolean",
                    "default": True,
                    "description": "Reduce embeddings to one vector per sequence (mean pooling).",
                },
                "use_half_precision": {
                    "type": "boolean",
                    "default": False,
                    "description": "Use half precision to reduce memory consumption.",
                },
            },
            "required": ["embedder_name", "sequence_data"],
        },
    },
    {
        "name": "train",
        "description": (
            "Train a custom prediction model with biotrainer. LONG-RUNNING: can take "
            "from minutes to hours depending on data and configuration. Returns the "
            "training result including the model hash needed for inference."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "config": _obj_schema(
                    "Biotrainer training configuration dict. Must include 'embedder_name' and 'protocol'."
                ),
                "training_data": SEQUENCE_DATA_SCHEMA,
            },
            "required": ["config", "training_data"],
        },
    },
    {
        "name": "inference",
        "description": (
            "Run inference with a model trained via biotrainer, identified by its model "
            "hash (or a previous train result). LONG-RUNNING for large datasets."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "model_result": {
                    "anyOf": [
                        {"type": "string", "description": "Model hash, e.g. from a previous train result."},
                        _obj_schema("BiotrainerModelResult as a dictionary (from a previous train call)."),
                    ],
                    "description": "Model hash or previous train result.",
                },
                "inference_data": SEQUENCE_DATA_SCHEMA,
            },
            "required": ["model_result", "inference_data"],
        },
    },
    {
        "name": "project",
        "description": (
            "Project embeddings into a 2D/3D protein space (ProtSpace) for visualization "
            "and analysis."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "embedder_name": {"type": "string", "description": "Embedder used to compute the embeddings."},
                "method": {"type": "string", "description": "Projection method, e.g. 'umap' or 'pca'."},
                "sequence_data": SEQUENCE_DATA_SCHEMA,
                "projection_config": _obj_schema("Projection configuration options."),
            },
            "required": ["embedder_name", "method", "sequence_data", "projection_config"],
        },
    },
    {
        "name": "predict",
        "description": (
            "Predict protein properties using pre-trained server-hosted models. "
            "API mode only (not available in local mode)."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "model_names": {
                    "type": "array",
                    "items": {"type": "string"},
                    "description": "Names of the pre-trained prediction models to apply.",
                },
                "sequence_data": SEQUENCE_DATA_SCHEMA,
            },
            "required": ["model_names", "sequence_data"],
        },
    },
    {
        "name": "cluster",
        "description": "Cluster sequences into groups based on sequence identity.",
        "input_schema": {
            "type": "object",
            "properties": {
                "sequence_data": SEQUENCE_DATA_SCHEMA,
                "sequence_identity_threshold": {
                    "type": "number",
                    "default": 0.3,
                    "description": "Sequence identity threshold for clustering.",
                },
            },
            "required": ["sequence_data"],
        },
    },
    {
        "name": "perplexity",
        "description": (
            "Calculate (pseudo)perplexity of protein sequences using a protein language model."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "sequence_data": SEQUENCE_DATA_SCHEMA,
                "plm_name": {
                    "type": "string",
                    "description": 'Protein language model name, e.g. "facebook/esm2_t6_8M_UR50D" or "prot_bert".',
                },
            },
            "required": ["sequence_data", "plm_name"],
        },
    },
    {
        "name": "analyze_proteins",
        "description": (
            "Unified protein analysis (API mode only): all pre-trained prediction models, "
            "perplexity, and ProtParam-style physico-chemical parameters. Returns one "
            "analysis result per sequence."
        ),
        "input_schema": {
            "type": "object",
            "properties": {
                "sequence_data": SEQUENCE_DATA_SCHEMA,
                "plm_name": {
                    "type": "string",
                    "description": "PLM for the perplexity calculation. Defaults to the server default.",
                },
            },
            "required": ["sequence_data"],
        },
    },
    {
        "name": "visualize",
        "description": (
            "Visualize a set of proteins (sequence length distribution, and label/split "
            "distributions when present). Charts are saved as SVG files and the file "
            "paths are returned."
        ),
        "input_schema": {
            "type": "object",
            "properties": {"sequence_data": SEQUENCE_DATA_SCHEMA},
            "required": ["sequence_data"],
        },
    },
]


class FacadeClient:
    """Lazily instantiated ``Biocentral`` facade matching the server config."""

    def __init__(self, config: McpConfig):
        self._config = config
        self._instance: Biocentral | None = None

    def get(self) -> Biocentral:
        if self._instance is None:
            logger.info(
                "initializing Biocentral facade (mode=%s, server_url=%s, device=%s)",
                self._config.mode, self._config.server_url or "<facade discovery>", self._config.device,
            )
            if self._config.mode == "api":
                server_url = self._config.server_url
                server_url = "localhost:9540"  # TODO DEBUG
                custom_api = (
                    BiocentralAPI(fixed_server_url=self._config.server_url)
                    if server_url else None
                )
                self._instance = Biocentral(mode="api", custom_api=custom_api)
            elif self._config.mode == "local":
                self._instance = Biocentral(mode="local", device=self._config.device)
            else:
                raise ValueError(f"Unknown mode: {self._config.mode!r}. Use 'api' or 'local'.")
        return self._instance


def to_jsonable(obj: Any) -> Any:
    """Convert facade result objects into JSON-serializable structures."""
    if obj is None or isinstance(obj, (str, int, float, bool)):
        return obj
    if isinstance(obj, np.ndarray):
        return obj.tolist()
    if isinstance(obj, EmbeddingsResult):
        return {seq_id: embedding.tolist() for seq_id, embedding in obj.to_dict().items()}
    if isinstance(obj, BaseModel):
        return obj.model_dump(mode="json")
    if is_dataclass(obj) and not isinstance(obj, type):
        return to_jsonable(asdict(obj))
    if isinstance(obj, dict):
        return {str(key): to_jsonable(value) for key, value in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [to_jsonable(value) for value in obj]
    return str(obj)


# --- Synchronous tool implementations (executed in threads) ------------------


def _embed(bc: Biocentral, args: dict[str, Any]) -> dict[str, Any]:
    result = bc.embed(
        embedder_name=args["embedder_name"],
        sequence_data=args["sequence_data"],
        reduce=args.get("reduce", True),
        use_half_precision=args.get("use_half_precision", False),
    )
    embeddings = to_jsonable(result)
    return {
        "embedder_name": args["embedder_name"],
        "num_sequences": len(embeddings),
        "embeddings": embeddings,
    }


def _train(bc: Biocentral, args: dict[str, Any]) -> Any:
    return to_jsonable(bc.train(config=args["config"], training_data=args["training_data"]))


def _inference(bc: Biocentral, args: dict[str, Any]) -> Any:
    return to_jsonable(
        bc.inference(model_result=args["model_result"], inference_data=args["inference_data"])
    )


def _project(bc: Biocentral, args: dict[str, Any]) -> Any:
    return to_jsonable(
        bc.project(
            embedder_name=args["embedder_name"],
            method=args["method"],
            sequence_data=args["sequence_data"],
            projection_config=args["projection_config"],
        )
    )


def _predict(bc: Biocentral, args: dict[str, Any]) -> Any:
    return to_jsonable(bc.predict(model_names=args["model_names"], sequence_data=args["sequence_data"]))


def _cluster(bc: Biocentral, args: dict[str, Any]) -> Any:
    return to_jsonable(
        bc.cluster(
            sequence_data=args["sequence_data"],
            sequence_identity_threshold=args.get("sequence_identity_threshold", 0.3),
        )
    )


def _perplexity(bc: Biocentral, args: dict[str, Any]) -> Any:
    return to_jsonable(bc.perplexity(sequence_data=args["sequence_data"], plm_name=args["plm_name"]))


def _analyze_proteins(bc: Biocentral, args: dict[str, Any]) -> Any:
    return to_jsonable(
        bc.analyze_proteins(sequence_data=args["sequence_data"], plm_name=args.get("plm_name"))
    )


def _visualize(bc: Biocentral, args: dict[str, Any], output_dir: str) -> dict[str, Any]:
    charts = bc.visualize(sequence_data=args["sequence_data"], save=False)
    target_dir = Path(output_dir)
    target_dir.mkdir(parents=True, exist_ok=True)
    files = []
    for index, chart in enumerate(charts):
        path = target_dir / f"biocentral_chart_{index}.svg"
        chart.save(path)
        files.append(str(path))
    return {"num_charts": len(charts), "files": files}


def _run_in_thread(func: Callable[[], Any]) -> Any:
    """Run a blocking facade call in a thread.

    stdout is redirected to stderr for the duration of the call: biocentral
    libraries print status messages (e.g. "Connected to ...") to stdout,
    which would corrupt the MCP protocol stream on the stdio transport.
    The protocol server holds the original stdout stream, so this is safe.
    """

    def run() -> Any:
        with contextlib.redirect_stdout(sys.stderr):
            return func()

    return asyncio.to_thread(run)


def build_handlers(config: McpConfig, facade: FacadeClient) -> dict[str, Callable[[dict[str, Any]], Awaitable[Any]]]:
    """Build async tool handlers. Facade calls are blocking, so they run in threads."""

    def async_wrap(func: Callable[[Biocentral, dict[str, Any]], Any]):
        async def wrapper(args: dict[str, Any]) -> Any:
            return await _run_in_thread(lambda: func(facade.get(), args))

        return wrapper

    handlers: dict[str, Callable[[dict[str, Any]], Awaitable[Any]]] = {
        "embed": async_wrap(_embed),
        "train": async_wrap(_train),
        "inference": async_wrap(_inference),
        "project": async_wrap(_project),
        "predict": async_wrap(_predict),
        "cluster": async_wrap(_cluster),
        "perplexity": async_wrap(_perplexity),
        "analyze_proteins": async_wrap(_analyze_proteins),
    }

    async def visualize(args: dict[str, Any]) -> Any:
        return await _run_in_thread(lambda: _visualize(facade.get(), args, config.output_dir))

    handlers["visualize"] = visualize
    return handlers
