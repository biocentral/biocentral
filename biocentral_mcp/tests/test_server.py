"""End-to-end tests for the biocentral MCP server (facade-based).

Each test spawns the real MCP server as a subprocess (stdio or streamable
HTTP transport) and talks to it with the official MCP client SDK, exactly
like an agent would. The biocentral backend is the stub from conftest.py,
so the full stack is exercised: MCP tool -> Biocentral facade -> generated
API client -> stub HTTP -> task polling -> result serialization.
"""

from __future__ import annotations

import asyncio
import os
import socket
import sys
import tempfile
from contextlib import asynccontextmanager

import mcp.types as types
from mcp import ClientSession
from mcp.client.stdio import StdioServerParameters, stdio_client
from mcp.client.streamable_http import streamable_http_client

EMBED_ARGS = {
    "embedder_name": "one_hot_encoding",
    "sequence_data": {"Seq1": "PRTEIN", "Seq2": "ACDEFGHIK"},
}

EXPECTED_TOOLS = {
    "embed", "train", "inference", "project", "predict",
    "cluster", "perplexity", "analyze_proteins", "visualize",
}


def _run(coro):
    return asyncio.run(coro)


@asynccontextmanager
async def _connected(stub, *extra_args, elicitation_callback=None):
    env = {**os.environ, "XDG_CACHE_HOME": tempfile.mkdtemp()}  # keep facade cache out of $HOME
    params = StdioServerParameters(
        command=sys.executable,
        args=["-m", "biocentral_mcp", "--server-url", stub["url"], *extra_args],
        env=env,
    )
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write, elicitation_callback=elicitation_callback) as session:
            await session.initialize()
            yield session


def _elicitation_callback(action: str, content=None, calls: list | None = None):
    async def callback(context, params):
        if calls is not None:
            calls.append(params)
        return types.ElicitResult(action=action, content=content)

    return callback


async def _check_tools_listed(stub):
    async with _connected(stub) as session:
        result = await session.list_tools()
        tools = {tool.name: tool for tool in result.tools}
        assert set(tools) == EXPECTED_TOOLS, f"unexpected tool set: {set(tools)}"

        embed_schema = tools["embed"].input_schema
        assert set(embed_schema["required"]) == {"embedder_name", "sequence_data"}
        assert embed_schema["properties"]["reduce"]["default"] is True


async def _check_embed_flow(stub):
    async with _connected(stub) as session:
        result = await session.call_tool("embed", EMBED_ARGS)
        assert not result.is_error, result.content[0].text
        data = result.structured_content
        assert data["num_sequences"] == 2
        assert data["embeddings"]["Seq1"] == [0.1, 0.2, 0.3]
        assert data["embeddings"]["Seq2"] == [0.1, 0.2, 0.3]

        # The facade forwarded the sequences to the backend.
        posts = [entry for entry in stub["handler"].requests_log if entry[0].endswith("/embed")]
        assert len(posts) == 1
        assert posts[0][1]["sequence_data"] == EMBED_ARGS["sequence_data"]


async def _check_visualize(stub, output_dir):
    async with _connected(stub, "--output-dir", output_dir) as session:
        result = await session.call_tool("visualize", {"sequence_data": EMBED_ARGS["sequence_data"]})
        assert not result.is_error, result.content[0].text
        data = result.structured_content
        assert data["num_charts"] >= 1
        assert len(data["files"]) == data["num_charts"]
        for file in data["files"]:
            assert file.startswith(output_dir)
            assert os.path.isfile(file)
            assert file.endswith(".svg")


async def _check_confirmation_declined(stub):
    calls: list = []
    callback = _elicitation_callback("decline", calls=calls)
    async with _connected(stub, "--confirm-long-tasks", elicitation_callback=callback) as session:
        result = await session.call_tool("train", {"config": {"embedder_name": "one_hot_encoding"},
                                                   "training_data": {"Seq1": "PRTEIN"}})
        assert result.is_error
        assert "not confirmed" in result.content[0].text
        assert len(calls) == 1  # the confirmation dialog was actually requested
        # No training request reached the backend.
        assert not any("start_training" in path for path, _ in stub["handler"].requests_log)


async def _check_confirmation_accepted(stub):
    calls: list = []
    callback = _elicitation_callback("accept", content={"proceed": True}, calls=calls)
    async with _connected(stub, "--confirm-long-tasks", elicitation_callback=callback) as session:
        result = await session.call_tool("train", {"config": {"embedder_name": "one_hot_encoding"},
                                                   "training_data": {"Seq1": "PRTEIN"}})
        assert len(calls) == 1
        # Execution proceeded past confirmation; it fails only because the
        # stub does not implement training (any execution error is fine).
        assert "not confirmed" not in result.content[0].text
        assert "requires user confirmation" not in result.content[0].text


async def _check_confirmation_unsupported_client(stub):
    # No elicitation_callback -> client does not advertise elicitation support.
    async with _connected(stub, "--confirm-long-tasks") as session:
        result = await session.call_tool("train", {"config": {"embedder_name": "one_hot_encoding"},
                                                   "training_data": {"Seq1": "PRTEIN"}})
        assert result.is_error
        assert "confirmation" in result.content[0].text.lower()
        assert not any("start_training" in path for path, _ in stub["handler"].requests_log)


async def _check_http_transport(stub, port):
    env = {**os.environ, "BIOCENTRAL_SERVER_URL": stub["url"], "XDG_CACHE_HOME": tempfile.mkdtemp()}
    process = await asyncio.create_subprocess_exec(
        sys.executable, "-m", "biocentral_mcp",
        "--transport", "http", "--host", "127.0.0.1", "--port", str(port),
        env=env,
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.PIPE,
    )
    try:
        for _ in range(100):
            try:
                reader, writer = await asyncio.open_connection("127.0.0.1", port)
                writer.close()
                break
            except OSError:
                await asyncio.sleep(0.1)
        else:
            raise RuntimeError("MCP HTTP server did not start")

        async with streamable_http_client(f"http://127.0.0.1:{port}/mcp") as (read, write):
            async with ClientSession(read, write) as session:
                await session.initialize()
                tools = await session.list_tools()
                assert {tool.name for tool in tools.tools} == EXPECTED_TOOLS
                result = await session.call_tool("embed", EMBED_ARGS)
                assert not result.is_error, result.content[0].text
                assert result.structured_content["embeddings"]["Seq1"] == [0.1, 0.2, 0.3]
    finally:
        process.terminate()
        await process.wait()


def _free_port():
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


def test_tools_listed(stub_server):
    _run(_check_tools_listed(stub_server))


def test_embed_flow(stub_server):
    _run(_check_embed_flow(stub_server))


def test_visualize(stub_server, tmp_path):
    _run(_check_visualize(stub_server, str(tmp_path)))


def test_confirmation_declined(stub_server):
    _run(_check_confirmation_declined(stub_server))


def test_confirmation_accepted(stub_server):
    _run(_check_confirmation_accepted(stub_server))


def test_confirmation_unsupported_client(stub_server):
    _run(_check_confirmation_unsupported_client(stub_server))


def test_http_transport(stub_server):
    _run(_check_http_transport(stub_server, _free_port()))
