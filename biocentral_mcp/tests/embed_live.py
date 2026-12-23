"""Live smoke tests for the biocentral MCP server (pytest).

Spawns the MCP server (stdio transport) pointed at a real biocentral server
and verifies the basic setup end-to-end: tool listing plus a simple embedding
request using the lightweight ``one_hot_encoding`` embedder (no model downloads).

These are live tests, not unit tests: they require a running biocentral server
and are skipped unless ``BIOCENTRAL_LIVE_SERVER_URL`` is set. CI runs them in
the ``api-integration-tests`` job, where a server is already running.

Usage:
    BIOCENTRAL_LIVE_SERVER_URL=http://localhost:9540 python -m pytest tests/ -v
"""

from __future__ import annotations

import asyncio
import os
import sys
from contextlib import asynccontextmanager

import pytest
from mcp import ClientSession
from mcp.client.stdio import StdioServerParameters, stdio_client

EXPECTED_TOOLS = {
    "embed", "train", "inference", "project", "predict",
    "cluster", "perplexity", "analyze_proteins", "visualize",
}

SEQUENCES = {"Seq1": "PRTEIN", "Seq2": "ACDE"}


def _server_url() -> str:
    url = os.environ.get("BIOCENTRAL_LIVE_SERVER_URL")
    if not url:
        pytest.skip("Set BIOCENTRAL_LIVE_SERVER_URL to run the live MCP smoke tests")
    return url


@asynccontextmanager
async def _connected(server_url: str):
    params = StdioServerParameters(
        command=sys.executable,
        args=["-m", "biocentral_mcp", "--server-url", server_url],
        env={**os.environ},
    )
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            yield session


async def _check_tools_listed(server_url: str) -> None:
    async with _connected(server_url) as session:
        tools = await session.list_tools()
        names = {tool.name for tool in tools.tools}
        assert EXPECTED_TOOLS <= names, f"missing tools: {sorted(EXPECTED_TOOLS - names)}"


async def _check_embed(server_url: str) -> None:
    async with _connected(server_url) as session:
        result = await session.call_tool(
            "embed",
            {"embedder_name": "one_hot_encoding", "sequence_data": SEQUENCES},
            read_timeout_seconds=120,
        )
        assert not result.is_error, result.content[0].text
        data = result.structured_content
        assert data["num_sequences"] == len(SEQUENCES), f"unexpected result: {data}"
        for seq_id, embedding in data["embeddings"].items():
            assert len(embedding) > 0, f"empty embedding for {seq_id}"


def test_tools_listed() -> None:
    asyncio.run(_check_tools_listed(_server_url()))


def test_embed() -> None:
    asyncio.run(_check_embed(_server_url()))
