# Build context: repository root.
#   docker build -f biocentral_mcp/Dockerfile -t biocentral-mcp .
# Note: the biotrainer directory is a git submodule — clone with --recurse-submodules.
FROM python:3.12-slim

WORKDIR /app

COPY biotrainer/biotrainer-core /app/biotrainer_core
COPY biocentral_api/python /app/biocentral_api_python
COPY biocentral_vis/python /app/biocentral_vis_python
COPY biocentral_python /app/biocentral_python
COPY biocentral_mcp /app/biocentral_mcp

RUN pip install --no-cache-dir \
        /app/biotrainer_core \
        /app/biocentral_api_python \
        /app/biocentral_vis_python \
        /app/biocentral_python \
        /app/biocentral_mcp

ENV BIOCENTRAL_MCP_TRANSPORT=http \
    BIOCENTRAL_MCP_HOST=0.0.0.0 \
    BIOCENTRAL_MCP_PORT=8765

EXPOSE 8765

CMD ["biocentral-mcp", "--transport", "http", "--host", "0.0.0.0", "--port", "8765"]
