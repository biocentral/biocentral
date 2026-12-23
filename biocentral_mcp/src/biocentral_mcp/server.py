"""MCP server assembly.

Exposes the high-level tools defined in ``facade.py`` (wrappers around
``biocentral.Biocentral``). No low-level/OpenAPI-generated tools are
included.

Long-running tools (``train``, ``inference``) can optionally require user
confirmation via MCP elicitation (``--confirm-long-tasks``): the server
asks the client to present a confirmation dialog to the user before
starting the computation.
"""

from __future__ import annotations

import json
import logging
import time
from typing import Any

import mcp.types as types
from mcp.server import Server

from . import __version__
from .config import McpConfig
from .facade import LONG_RUNNING_TOOLS, TOOL_DEFINITIONS, FacadeClient, build_handlers

logger = logging.getLogger(__name__)

# Cap for the human-readable text content; structured_content stays complete.
_MAX_TEXT_CHARS = 8000

_CONFIRMATION_SCHEMA: dict[str, Any] = {
    "type": "object",
    "properties": {
        "proceed": {
            "type": "boolean",
            "description": "Set to true to approve starting the computation.",
        }
    },
}


def _text_result(text: str, *, is_error: bool = False) -> types.CallToolResult:
    return types.CallToolResult(
        content=[types.TextContent(type="text", text=text)],
        is_error=is_error,
    )


def _json_result(payload: Any) -> types.CallToolResult:
    structured = payload if isinstance(payload, dict) else {"result": payload}
    text = payload if isinstance(payload, str) else json.dumps(payload, indent=2)
    if len(text) > _MAX_TEXT_CHARS:
        text = text[:_MAX_TEXT_CHARS] + "\n... (truncated; see structured content for the full result)"
    return types.CallToolResult(
        content=[types.TextContent(type="text", text=text)],
        structured_content=structured,
    )


async def _confirm_long_task(context, tool_name: str) -> str | None:
    """Ask the user for confirmation. Returns None if confirmed, else an error message."""
    message = (
        f"The biocentral tool '{tool_name}' starts a long-running computation that can "
        "take from several minutes to hours. Approve executing this task?"
    )
    try:
        result = await context.session.elicit_form(
            message=message,
            requested_schema=_CONFIRMATION_SCHEMA,
            related_request_id=context.request_id,
        )
    except Exception as exc:
        return (
            f"The long-running tool '{tool_name}' requires user confirmation, but the MCP "
            f"client did not complete the confirmation dialog (elicitation unsupported or "
            f"failed: {exc}). Use a client with elicitation support or start the server "
            "without --confirm-long-tasks."
        )
    if result.action == "accept" and (result.content is None or result.content.get("proceed", True)):
        logger.info("user confirmed long-running tool '%s'", tool_name)
        return None
    logger.warning("long-running tool '%s' was not confirmed (action: %s)", tool_name, result.action)
    return (
        f"Execution of the long-running tool '{tool_name}' was not confirmed "
        f"(client action: {result.action})."
    )


def create_server(config: McpConfig) -> Server:
    facade = FacadeClient(config)
    handlers = build_handlers(config, facade)

    async def on_list_tools(context, params) -> types.ListToolsResult:
        return types.ListToolsResult(
            tools=[
                types.Tool(name=definition["name"], description=definition["description"],
                           input_schema=definition["input_schema"])
                for definition in TOOL_DEFINITIONS
            ]
        )

    async def on_call_tool(context, params) -> types.CallToolResult:
        name = params.name
        args = params.arguments or {}
        handler = handlers.get(name)
        if handler is None:
            logger.warning("unknown tool requested: %s", name)
            return _text_result(f"Unknown tool: {name}", is_error=True)

        started = time.monotonic()
        arg_summary = json.dumps(args, default=str)
        if len(arg_summary) > 500:
            arg_summary = arg_summary[:500] + "..."
        logger.info("tool '%s' called with args: %s", name, arg_summary)

        if config.confirm_long_tasks and name in LONG_RUNNING_TOOLS:
            logger.info("requesting user confirmation for long-running tool '%s'", name)
            confirmation_error = await _confirm_long_task(context, name)
            if confirmation_error is not None:
                logger.warning("confirmation for '%s' failed: %s", name, confirmation_error)
                return _text_result(confirmation_error, is_error=True)

        try:
            payload = await handler(args)
            logger.info("tool '%s' finished successfully in %.1fs", name, time.monotonic() - started)
            return _json_result(payload)
        except Exception as exc:
            # Report tool errors in-band so the agent can see and self-correct.
            logger.warning("tool '%s' failed after %.1fs: %s: %s",
                           name, time.monotonic() - started, type(exc).__name__, exc)
            return _text_result(f"{type(exc).__name__}: {exc}", is_error=True)

    return Server(
        "biocentral",
        version=__version__,
        description="MCP tools for the biocentral biomedical AI ecosystem.",
        on_list_tools=on_list_tools,
        on_call_tool=on_call_tool,
    )
