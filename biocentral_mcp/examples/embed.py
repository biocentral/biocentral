"""Example MCP client: compute embeddings through the biocentral facade tools.

The facade hides the asynchronous server task pattern: a single ``embed``
tool call returns the embeddings directly.

Usage:
    # Starts the MCP server as a subprocess (stdio transport), api mode:
    python examples/embed.py --backend-url http://localhost:9540

    # Local in-process computation (requires pip install biocentral[local]):
    python examples/embed.py --mode local

    # Or connect to an MCP server already running over HTTP:
    python examples/embed.py --mcp-url http://127.0.0.1:8765/mcp
"""

from __future__ import annotations

import argparse
import asyncio
import os
import sys

from mcp import ClientSession
from mcp.client.stdio import StdioServerParameters, stdio_client
from mcp.client.streamable_http import streamable_http_client


async def _run_flow(session: ClientSession) -> None:
    await session.initialize()

    tools = await session.list_tools()
    print(f"Connected. Available tools: {', '.join(t.name for t in tools.tools)}")

    print("\nComputing embeddings ...")
    result = await session.call_tool("embed", {
        "embedder_name": "one_hot_encoding",
        "sequence_data": {"Seq1": "PRTEIN", "Seq2": "ACDEFGHIK"},
    })
    if result.is_error:
        print(result.content[0].text)
        return

    data = result.structured_content
    print(f"Embedder: {data['embedder_name']}, sequences: {data['num_sequences']}")
    for seq_id, embedding in data["embeddings"].items():
        print(f"  {seq_id}: {len(embedding)} value(s), preview: {embedding[:5]}")

    print("\nCreating visualizations ...")
    viz_result = await session.call_tool("visualize", {"sequence_data": {"Seq1": "PRTEIN", "Seq2": "ACDEFGHIK"}})
    if viz_result.is_error:
        print(viz_result.content[0].text)
        return
    for file in viz_result.structured_content["files"]:
        print(f"  saved chart: {file}")


async def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--backend-url", default=os.environ.get("BIOCENTRAL_SERVER_URL"),
                        help="biocentral server API used by the spawned MCP server (api mode)")
    parser.add_argument("--mode", choices=["api", "local"], default="api",
                        help="Execution mode of the spawned MCP server")
    parser.add_argument("--mcp-url", default=None,
                        help="Connect to an existing MCP server over streamable HTTP")
    args = parser.parse_args()

    if args.mcp_url:
        async with streamable_http_client(args.mcp_url) as (read, write):
            async with ClientSession(read, write) as session:
                await _run_flow(session)
    else:
        cli_args = ["-m", "biocentral_mcp", "--mode", args.mode]
        if args.backend_url:
            cli_args += ["--server-url", args.backend_url]
        params = StdioServerParameters(
            command=sys.executable,
            args=cli_args,
            env={**os.environ},
        )
        async with stdio_client(params) as (read, write):
            async with ClientSession(read, write) as session:
                await _run_flow(session)


if __name__ == "__main__":
    asyncio.run(main())
