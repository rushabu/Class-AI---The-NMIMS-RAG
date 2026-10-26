# Installation and operation

Run commands from the project root unless explicitly stated. Use Python 3.13;
this PC's environment uses Python 3.13. Keep Ollama running on the host for either
local or Docker execution. Required Ollama models:

```powershell
ollama pull gemma3:12b
ollama pull bge-m3
```

The API and faculty indexer also load Hugging Face `BAAI/bge-m3` and
`BAAI/bge-reranker-v2-m3`. They download on first use. CPU execution is supported;
model loading and generation may be slow. These model files are separate from
Ollama's quantized models.

## Windows: local API with Docker Qdrant

Start Docker Desktop and Ollama, then:

```powershell
.\setup.ps1 -Mode Local
.\venv\Scripts\python.exe faculty_part/scripts/ingest_new.py
.\venv\Scripts\python.exe student_part/ingest/index.py --append
.\run_local.ps1
```

Faculty ingestion defaults to `faculty_part/data/raw/` and its metadata JSON.
Student ingestion reads Markdown/PDF files in its syllabus/question-paper folders.
`--append` preserves the collection; student point IDs are stable, so repeating the
same import updates identical chunks rather than duplicating them. Removed or
changed chunks are not automatically deleted. For a deliberate full rebuild,
stop the API and run student indexing without `--append`; **that deletes and
recreates only the selected student collection**. Never delete Docker volumes
merely to restart the app.

On a fresh checkout, setup creates ignored per-service `.env` files and fills
missing demo accounts: `student@nmims.edu`, `faculty@nmims.edu`, `admin@nmims.edu`,
password `demo123`. Existing accounts are kept, so their passwords can differ.
Change demo accounts in `faculty_part/.env` and `.env.docker` as needed. Account
format is `email:bcrypt_hash:role:name`; use single quotes around the full value.

```powershell
.\venv\Scripts\python.exe -c "import bcrypt; print(bcrypt.hashpw(b'new-password', bcrypt.gensalt()).decode())"
```

These are demo credentials for local use. Do not publish private API keys.

## Docker API and Qdrant

```powershell
.\setup.ps1 -Mode Docker
# Index faculty documents inside the running API container:
docker compose exec faculty_api python scripts/ingest_new.py
# Build/run student indexing while preserving existing points:
docker compose --profile indexing run --build --rm student_indexer
# Reload answer caches and BM25 after ingestion:
docker compose restart faculty_api
docker compose logs -f faculty_api
```

The root Compose file is the only service definition. It keeps the existing named
volumes and uses `.env.docker`; Compose overrides Qdrant/Ollama URLs to service/host
addresses. Both images include Tesseract and Poppler; their pip install also checks the
PyTorch CPU wheel index. Student Markdown is included
in Docker build context. Bind mounts also expose your source data in containers.
The Qdrant server image is pinned to v1.17.1, matching the client minor version.
Runtime Python packages use the lock.

If Ollama on Windows rejects container connections, configure its host listener
(`OLLAMA_HOST=0.0.0.0:11434`), restart Ollama, and restrict access with the local
firewall. `host.docker.internal` points from containers to the host. Local Python
uses `http://localhost:11434` instead.

## Linux/macOS

```bash
bash setup.sh local
venv/bin/python faculty_part/scripts/ingest_new.py
venv/bin/python student_part/ingest/index.py --append
venv/bin/python -m uvicorn src.api.main:app --app-dir faculty_part --port 8000
# Or build the containerized API:
bash setup.sh docker
```

## OCR

Digital PDFs can be read without OCR system packages. Scanned PDFs need Tesseract;
faculty extraction can also use Poppler for PDF rendering. Install them on Windows
and put their executables on PATH. Alternatively, set `TESSERACT_PATH` to the full
path of `tesseract.exe` in the relevant `.env`. Docker installs both tools.
Unsupported/unreadable student inputs fail visibly instead of silently disappearing.

## Checks and troubleshooting

```powershell
.\venv\Scripts\python.exe -m pip install -r requirements-dev.txt
.\venv\Scripts\python.exe -m pytest
.\venv\Scripts\python.exe -m pip check
docker compose config --quiet
.\health_check.ps1
```

- API: http://localhost:8000/signin; Swagger: http://localhost:8000/docs.
- Qdrant dashboard: http://localhost:6333/dashboard (6334 is gRPC).
- Connection failures: check Docker Desktop, `docker compose ps`, `ollama list`.
- Empty answers: inspect collections with
  `python faculty_part/scripts/check_collections.py`; index data, then restart API.
- Sign-in fails: check configured accounts. API restarts invalidate existing tokens.
- Local start: run `run_local.ps1` to add `faculty_part` to Python's import path.
- GPU: the default works on CPU. Install a suitable PyTorch CUDA build separately
  if required; avoid mixing incompatible Torch/Transformers package versions.
- Stop containers: `docker compose down`. Do not add `-v` unless intentionally
  deleting indexed data, caches, and conversations.

## Cached models on this PC

The existing local faculty `.env` sets `LOCAL_MODELS_ONLY=1` because both BGE
checkpoints are already cached. This avoids failing Hugging Face update requests.
Leave it at `0` on a fresh machine until the models are downloaded. If the cache
is removed, switch it back to `0`. Docker uses its own Hugging Face cache volume
and defaults to allowing downloads. Setup detects the common Windows Tesseract
installation locations and fills an empty local `TESSERACT_PATH` automatically.

`LLM_TIMEOUT_SECONDS` defaults to 300 seconds per generation attempt. Increase it
for slower CPUs. The client retries failed/empty generations up to two times.
