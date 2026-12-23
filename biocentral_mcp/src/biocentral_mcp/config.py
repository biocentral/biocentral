"""Configuration for the biocentral MCP server.

All settings can be provided as CLI arguments (see ``biocentral_mcp.__main__``)
or environment variables:

- ``BIOCENTRAL_SERVER_URL``: base URL of the biocentral server API for
  ``api`` mode. If unset, the facade's own URL discovery is used
  (local default + hosted API).
- ``BIOCENTRAL_MODE``: ``api`` (default, remote biocentral server) or
  ``local`` (in-process computation via biotrainer, requires
  ``pip install biocentral[local]``).
- ``BIOCENTRAL_DEVICE``: device for local mode, e.g. ``cuda`` or ``cpu``.
- ``BIOCENTRAL_MCP_TRANSPORT``: ``stdio`` (default) or ``http``.
- ``BIOCENTRAL_MCP_HOST`` / ``BIOCENTRAL_MCP_PORT``: bind address for the
  HTTP transport (default ``127.0.0.1:8765``).
- ``BIOCENTRAL_MCP_CONFIRM_LONG_TASKS``: if ``1``, ask for user confirmation
  via MCP elicitation before long-running tools (``train``, ``inference``).
- ``BIOCENTRAL_MCP_OUTPUT_DIR``: directory where ``visualize`` saves charts
  (default ``biocentral_output``).
"""

from __future__ import annotations

import os
from dataclasses import dataclass

DEFAULT_HOST = "127.0.0.1"
DEFAULT_PORT = 8765
DEFAULT_OUTPUT_DIR = "biocentral_output"
DEFAULT_BIOCENTRAL_SERVER_URL = "localhost:9540"

_TRUE_VALUES = {"1", "true", "yes", "on"}


@dataclass
class McpConfig:
    server_url: str | None = None
    mode: str = "api"  # "api" | "local"
    device: str | None = None
    transport: str = "stdio"  # "stdio" | "http"
    host: str = DEFAULT_HOST
    port: int = DEFAULT_PORT
    confirm_long_tasks: bool = False
    output_dir: str = DEFAULT_OUTPUT_DIR


def load_config(env: dict[str, str] | None = None) -> McpConfig:
    env = os.environ if env is None else env
    return McpConfig(
        server_url=env.get("BIOCENTRAL_SERVER_URL") or DEFAULT_BIOCENTRAL_SERVER_URL,
        mode=env.get("BIOCENTRAL_MODE", "api"),
        device=env.get("BIOCENTRAL_DEVICE") or None,
        transport=env.get("BIOCENTRAL_MCP_TRANSPORT", "stdio"),
        host=env.get("BIOCENTRAL_MCP_HOST", DEFAULT_HOST),
        port=int(env.get("BIOCENTRAL_MCP_PORT", str(DEFAULT_PORT))),
        confirm_long_tasks=env.get("BIOCENTRAL_MCP_CONFIRM_LONG_TASKS", "").lower() in _TRUE_VALUES,
        output_dir=env.get("BIOCENTRAL_MCP_OUTPUT_DIR", DEFAULT_OUTPUT_DIR),
    )
