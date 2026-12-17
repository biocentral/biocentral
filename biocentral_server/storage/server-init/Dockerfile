FROM python:3.12-slim

RUN apt-get update && apt-get install -y curl wget ca-certificates && \
    rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir httpx tqdm onnx "biopython>=1.85,<2.0.0"

COPY storage/server-init/init_server.py /usr/local/bin/init_server.py
COPY biocentral_server/server_management/databases/uniprot_store/uniprot_store.py /usr/local/bin/uniprot_store.py
RUN chmod +x /usr/local/bin/init_server.py

WORKDIR /app

ENTRYPOINT ["python", "/usr/local/bin/init_server.py"]
