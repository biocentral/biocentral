# Biocentral MCP Server

MCP server that exposes the [biocentral Python facade](../biocentral_python)
(`biocentral.Biocentral`) as tools for LLM agents (JetBrains Air, Cursor,
Claude Desktop, ...).

The facade is the unified, user-facing entry point of the biocentral Python
ecosystem: it normalizes inputs (sequence dicts, FASTA paths), polls
asynchronous server tasks, and returns typed results. Wrapping it gives
agents synchronous, result-returning tools — no raw HTTP endpoints, no
task-ID handling.

## Architecture

```
LLM agent (any MCP client)
        │ MCP (stdio or streamable HTTP)
        ▼
[biocentral_mcp]  high-level tools wrapping biocentral.Biocentral
        │
        ▼
[Biocentral facade] (biocentral_python)
        ├── api mode    -> biocentral_server (existing FastAPI deployment)
        └── local mode  -> in-process biotrainer computation
```

Only functionality that exists on the facade is exposed. Server-only
endpoints (active learning, low-level task control, ...) are intentionally
not included; see [Future work](#future-work).

## Tools

| Tool | Facade method | Notes |
|---|---|---|
| `embed` | `Biocentral.embed` | Returns sequence ID -> embedding vector mapping |
| `train` | `Biocentral.train` | Long-running; returns model hash |
| `inference` | `Biocentral.inference` | Long-running on large datasets |
| `project` | `Biocentral.project` | ProtSpace projections |
| `predict` | `Biocentral.predict` | API mode only |
| `cluster` | `Biocentral.cluster` | Sequence identity clustering |
| `perplexity` | `Biocentral.perplexity` | PLM perplexity |
| `analyze_proteins` | `Biocentral.analyze_proteins` | API mode only |
| `visualize` | `Biocentral.visualize` | Saves SVG charts, returns file paths |

Sequence data inputs accept a dict (`{"seq1": "MKTL"}`) or a FASTA path.
FASTA paths only work when agent and MCP server share a filesystem
(typical for stdio transport); otherwise pass dicts.

## Long-running tasks and confirmation

Tool calls block until the computation finishes (the facade polls the
server task internally). Short and medium jobs are unproblematic; for very
long jobs the MCP client's read timeout is the limiting factor and can be
configured per client.

In practice, expensive actions are usually confirmed at the **host level**:
MCP clients such as JetBrains Air (ACP permission gates) or Claude Desktop
ask the user before executing tool calls. On top of that, this server can
request an additional confirmation **during tool execution** using MCP
elicitation:

```bash
biocentral-mcp --confirm-long-tasks
# or: BIOCENTRAL_MCP_CONFIRM_LONG_TASKS=1
```

With this flag, `train` and `inference` first ask the client to show a
confirmation dialog to the user. If the client does not support elicitation,
the call is refused with a clear error instead of starting the computation.
Extend `LONG_RUNNING_TOOLS` in `facade.py` to cover more tools.

## Quickstart

```bash
cd biocentral_mcp
uv venv .venv
uv pip install --python .venv/bin/python -e .

# stdio transport, api mode (defaults to the facade's URL discovery):
.venv/bin/biocentral-mcp --server-url http://localhost:9540

# local in-process computation (requires pip install biocentral[local]):
.venv/bin/biocentral-mcp --mode local --device cuda

# HTTP transport:
.venv/bin/biocentral-mcp --transport http --host 127.0.0.1 --port 8765
```

### Configuration

CLI arguments override environment variables.

| Environment variable | Default | Purpose |
|---|---|---|
| `BIOCENTRAL_SERVER_URL` | facade discovery | Server API URL (api mode) |
| `BIOCENTRAL_MODE` | `api` | `api` or `local` |
| `BIOCENTRAL_DEVICE` | — | Device for local mode (`cuda`, `cpu`) |
| `BIOCENTRAL_MCP_TRANSPORT` | `stdio` | `stdio` or `http` |
| `BIOCENTRAL_MCP_HOST` / `BIOCENTRAL_MCP_PORT` | `127.0.0.1:8765` | HTTP bind address |
| `BIOCENTRAL_MCP_CONFIRM_LONG_TASKS` | `0` | Confirm `train`/`inference` via dialog |
| `BIOCENTRAL_MCP_OUTPUT_DIR` | `biocentral_output` | Where `visualize` saves SVGs |

### Client configuration example (JetBrains Air / Claude Desktop / ...)

```json
{
  "mcpServers": {
    "biocentral": {
      "command": "/path/to/biocentral_mcp/.venv/bin/biocentral-mcp",
      "args": ["--server-url", "http://localhost:9540"]
    }
  }
}
```

For HTTP transport, use the server URL `http://127.0.0.1:8765/mcp` instead.

## Logging

The server logs to **stderr** (stdout is reserved for the MCP protocol on the
stdio transport), so `biocentral-mcp` is never silent: it prints a startup
summary (transport, mode, server URL, exposed tools) and one line per tool
call with arguments, duration, and errors. Verbosity is controlled with
`--log-level DEBUG|INFO|WARNING|ERROR` (default `INFO`).

During facade calls, stdout is redirected to stderr as well: biocentral
libraries print status messages (e.g. `Connected to ...`) that would
otherwise corrupt the stdio protocol stream.

## Example

```bash
# api mode against a running biocentral server:
.venv/bin/python examples/embed.py --backend-url http://localhost:9540

# local mode:
.venv/bin/python examples/embed.py --mode local
```

The example lists the available tools, computes embeddings, and creates
SVG visualizations.

## Testing

Live smoke tests (`tests/embed_live.py`, pytest) spawn the MCP server (stdio
transport) against a real biocentral server and verify the basic setup
end-to-end: tool listing plus a simple `embed` call with the lightweight
`one_hot_encoding` embedder (no model downloads).

```bash
# Start a biocentral server first, then:
uv pip install --python .venv/bin/python -e '.[dev]'
BIOCENTRAL_LIVE_SERVER_URL=http://localhost:9540 .venv/bin/python -m pytest tests/ -v
```

The tests are skipped when `BIOCENTRAL_LIVE_SERVER_URL` is not set. CI runs
them in the `api-integration-tests` job (`.github/workflows/ci.yml`), where a
biocentral server is already started; they are triggered by changes in
`biocentral_mcp/**` and the facade dependency packages.

## Deployment

`Dockerfile` (build context: repository root) packs the MCP server as a
sidecar next to `biocentral_server`:

```yaml
# snippet for docker-compose.yml
services:
  mcp:
    build:
      context: .
      dockerfile: biocentral_mcp/Dockerfile
    environment:
      BIOCENTRAL_SERVER_URL: http://server:9540
    ports:
      - "8765:8765"
```

The HTTP endpoint is served at `/mcp`. The built-in DNS-rebinding
protection is only enabled for localhost bindings; for remote exposure,
put an authenticating reverse proxy in front. Note that `biotrainer` is a
git submodule — clone with `--recurse-submodules` for Docker builds.

## Future work

- **Low-level escape hatch**: server-only endpoints (active learning,
  custom model config, low-level `task_status`) could be added as
  OpenAPI-generated proxy tools alongside the facade tools.
- **IRE project-state tools**: tools that introspect the IRE project
  directory and produce written summaries belong to the IRE side and could
  be added later as an additional MCP provider next to the IRE.
- **Progress notifications**: facade calls currently block; streaming
  progress via MCP progress notifications would improve long-running UX.
- **PyPI publication**: drop the `[tool.uv.sources]` section in
  `pyproject.toml` to depend on published packages instead of the
  repository checkout.
