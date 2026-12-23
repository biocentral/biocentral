"""Entry point for the biocentral MCP server.

Usage:
    biocentral-mcp                                  # stdio transport (default)
    biocentral-mcp --transport http --port 8765     # streamable HTTP transport
    biocentral-mcp --mode local --device cuda       # local in-process computation
    biocentral-mcp --confirm-long-tasks             # confirm train/inference via dialog

Configuration via CLI arguments overrides environment variables (see
biocentral_mcp.config).
"""

from __future__ import annotations

import argparse
import asyncio
import logging
import sys

from . import __version__
from .config import DEFAULT_HOST, DEFAULT_PORT, McpConfig, load_config
from .facade import TOOL_DEFINITIONS
from .server import create_server

logger = logging.getLogger("biocentral_mcp")


def _configure_logging(level: str) -> None:
    # All logs go to stderr: stdout is reserved for the MCP protocol on the
    # stdio transport.
    logging.basicConfig(
        level=level,
        stream=sys.stderr,
        format="%(asctime)s | %(levelname)-7s | %(name)s | %(message)s",
        datefmt="%H:%M:%S",
        force=True,
    )
    for noisy_logger in ("httpx", "urllib3", "anyio", "httpcore"):
        logging.getLogger(noisy_logger).setLevel(logging.WARNING)


async def _run_stdio(server) -> None:
    from mcp.server.stdio import stdio_server

    async with stdio_server() as (read_stream, write_stream):
        await server.run(read_stream, write_stream, server.create_initialization_options())


def _run_http(server, host: str, port: int) -> None:
    import uvicorn

    app = server.streamable_http_app(host=host)
    uvicorn.run(app, host=host, port=port, log_level="info")


def main() -> None:
    env_config = load_config()
    parser = argparse.ArgumentParser(
        prog="biocentral-mcp",
        description="MCP server exposing the biocentral Python facade as agent tools.",
    )
    parser.add_argument("--transport", choices=["stdio", "http"], default=env_config.transport)
    parser.add_argument("--server-url", default=env_config.server_url,
                        help="Base URL of the biocentral server API (api mode only)")
    parser.add_argument("--mode", choices=["api", "local"], default=env_config.mode,
                        help="api: remote biocentral server; local: in-process biotrainer computation")
    parser.add_argument("--device", default=env_config.device,
                        help="Device for local mode, e.g. cuda or cpu")
    parser.add_argument("--host", default=env_config.host or DEFAULT_HOST)
    parser.add_argument("--port", type=int, default=env_config.port or DEFAULT_PORT)
    parser.add_argument("--confirm-long-tasks", action="store_true", default=env_config.confirm_long_tasks,
                        help="Ask for user confirmation (MCP elicitation) before train/inference")
    parser.add_argument("--output-dir", default=env_config.output_dir,
                        help="Directory where visualize saves SVG charts")
    parser.add_argument("--log-level", choices=["DEBUG", "INFO", "WARNING", "ERROR"], default="INFO",
                        help="Logging verbosity (logs are written to stderr)")
    args = parser.parse_args()

    _configure_logging(args.log_level)

    config = McpConfig(
        server_url=args.server_url,
        mode=args.mode,
        device=args.device,
        transport=args.transport,
        host=args.host,
        port=args.port,
        confirm_long_tasks=args.confirm_long_tasks,
        output_dir=args.output_dir,
    )
    server = create_server(config)

    logger.info("starting biocentral-mcp %s", __version__)
    logger.info(
        "transport=%s | mode=%s | server_url=%s | confirm_long_tasks=%s",
        config.transport, config.mode, config.server_url or "<facade discovery>", config.confirm_long_tasks,
    )
    logger.info("exposed tools: %s", ", ".join(definition["name"] for definition in TOOL_DEFINITIONS))
    if config.transport == "stdio":
        logger.info("stdio transport ready - waiting for MCP requests (logs on stderr)")
        asyncio.run(_run_stdio(server))
    else:
        logger.info("MCP endpoint: http://%s:%d/mcp", config.host, config.port)
        _run_http(server, config.host, config.port)


if __name__ == "__main__":
    main()
