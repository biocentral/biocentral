"""Test fixtures: a stub biocentral server speaking the client protocol.

The stub implements just enough of the real API for the facade's generated
client to work end-to-end without real computation:

- GET  /health -> version info (required by BiocentralAPI health checks)
- POST /api/v1/embeddings_service/embed -> {"task_id": ...}; builds a real
  HDF5 embeddings payload (base64) keyed by sequence hashes, exactly like
  the server does
- GET  /api/v1/biocentral_service/task_status/{task_id} -> FINISHED with
  the embeddings payload
- Any other route -> 404 (and is recorded in the request log)

All requests are recorded so tests can assert what the facade sent.
"""

from __future__ import annotations

import base64
import io
import json
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import h5py
import numpy as np
import pytest

from biocentral_api.utils import calculate_sequence_hash

TASK_ID = "stub-task-1"


def _build_embeddings_payload(sequence_data: dict[str, str]) -> str:
    """Create a base64-encoded HDF5 file like the server returns in TaskDTO.embeddings_file."""
    buffer = io.BytesIO()
    with h5py.File(buffer, "w") as h5_file:
        for seq in sequence_data.values():
            h5_file.create_dataset(calculate_sequence_hash(seq), data=np.array([0.1, 0.2, 0.3]))
    return base64.b64encode(buffer.getvalue()).decode()


class _StubHandler(BaseHTTPRequestHandler):
    requests_log: list[tuple[str, dict | None]] = []
    embeddings_payload: str | None = None

    def log_message(self, *args):  # silence test output
        pass

    def _send_json(self, payload, status=200):
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _read_body(self) -> dict:
        length = int(self.headers.get("Content-Length", 0))
        return json.loads(self.rfile.read(length)) if length else {}

    def do_POST(self):
        body = self._read_body()
        type(self).requests_log.append((self.path, body))
        if self.path == "/api/v1/embeddings_service/embed":
            type(self).embeddings_payload = _build_embeddings_payload(body["sequence_data"])
            self._send_json({"task_id": TASK_ID})
        else:
            self._send_json({"detail": f"not found: {self.path}"}, status=404)

    def do_GET(self):
        type(self).requests_log.append((self.path, None))
        if self.path == "/health":
            self._send_json({"status": "ok", "version": "2.0.1"})
        elif self.path == f"/api/v1/biocentral_service/task_status/{TASK_ID}":
            self._send_json({"dtos": [{"status": "FINISHED", "embeddings_file": type(self).embeddings_payload}]})
        else:
            self._send_json({"detail": "not found"}, status=404)


@pytest.fixture()
def stub_server():
    _StubHandler.requests_log = []
    _StubHandler.embeddings_payload = None
    server = ThreadingHTTPServer(("127.0.0.1", 0), _StubHandler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    try:
        yield {"url": f"http://127.0.0.1:{server.server_port}", "handler": _StubHandler, "task_id": TASK_ID}
    finally:
        server.shutdown()
        thread.join()
