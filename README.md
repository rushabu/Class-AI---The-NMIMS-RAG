# ClassAI — NMIMS knowledge assistant

ClassAI answers questions about faculty policies, academic guidelines, syllabuses,
and examination papers. It retrieves document excerpts and asks an LLM to produce
structured answers with source references. This is a local submission/demo system.

Integrated from [Shrey-Parekh/ClassAi](https://github.com/Shrey-Parekh/ClassAi)
at commit `8d82d2b`, while retaining this project's directory names, source data,
and Docker deployment. See [integration notes](md_files/INTEGRATION.md).

## Architecture

- `faculty_part/`: the shared FastAPI application, role routing, retrieval,
  generation, faculty ingestion, and plain HTML/CSS/JavaScript frontend.
- `student_part/ingest/`: the student document extraction/chunking/indexing path.
  There is one shared chat API; students do not run another server.
- Qdrant: `faculty_chunks` for faculty documents and `academic_rag` for student
  materials. Faculty metadata is flat; student metadata is nested under `metadata`.
- Retrieval: BGE-M3 dense embeddings plus BM25 keyword search, weighted reciprocal
  rank fusion, and the BGE reranker. The reranker uses Sentence Transformers'
  CrossEncoder with sigmoid scores; both collections share its loaded model.
- Generation: Ollama (`gemma3:12b` by default), or optional Gemini configured in
  `.env`. Faculty indexing/query embeddings use `BAAI/bge-m3`; student indexing
  uses the corresponding Ollama `bge-m3` model. Keep their dimensions compatible.
- Chat: conversation history, follow-up question rewriting, output-format choices,
  source display, cache, and SSE progress events followed by the complete answer.
  SSE does not stream individual LLM tokens.

## Run on this PC

Python 3.13, Docker Desktop, and Ollama are installed. Docker Desktop and Ollama
must be running. Python dependencies are isolated in `venv/`.

```powershell
# From the project root:
.\setup.ps1 -Mode Local
# Index source documents using INSTALL.md, then:
.\run_local.ps1
```

For the containerized API:

```powershell
.\setup.ps1 -Mode Docker
```

Open [sign-in](http://localhost:8000/signin), [API docs](http://localhost:8000/docs),
or the [Qdrant dashboard](http://localhost:6333/dashboard).
Port **6333** serves Qdrant REST and the dashboard; **6334** serves gRPC.

[INSTALL.md](INSTALL.md) contains indexing commands, account setup, Linux/macOS
instructions, and troubleshooting. Setup does not delete or re-index collections.

## Configuration and data

- `faculty_part/.env` and `student_part/.env`: ignored local configuration.
- `.env.local`, `.env.docker`, `.env.example`: local/Docker templates. The demo
  setup fills missing Docker account values; existing local accounts are preserved.
- Process environment variables override `.env` values, including in Docker.
- `requirements.txt`: supported runtime dependency ranges; `requirements-lock.txt`:
  exact direct runtime versions validated on Windows; `requirements-prod.txt`:
  includes that lock; `requirements-dev.txt`: runtime plus testing tools.
- Faculty inputs live in `faculty_part/data/raw/`, described by
  `faculty_part/data/metadata.json`. Supported ingestion formats: PDF, PNG, JPG,
  JPEG, TIFF, TXT, Markdown, JSON, CSV, XLSX. Legacy DOCX/XLS are not supported.
- Student Markdown/PDF inputs live in `student_part/data/syllabus/` and
  `student_part/data/question_papers/`. Markdown preserves course/unit/question
  structure; unstructured PDFs use size-based splitting. Scanned PDFs need OCR.
- All original source data remains intact, including the syllabus PDF. Raw PDFs
  are generally ignored by Git, so copy them separately when moving machines.
- Qdrant, caches, BM25 indexes, logs, and conversations are generated state.
  Docker uses named volumes; keep them when restarting the stack.

## Access and API

| Role | Collections searched |
| --- | --- |
| Student | Student only |
| Faculty / admin | Faculty, student, or both, selected per query |
| Missing/invalid token | Student only, matching upstream's anonymous fallback |

Accounts come from `DEMO_USER_STUDENT`, `DEMO_USER_FACULTY`, and `DEMO_USER_ADMIN`.
Passwords are bcrypt hashes. Sign-in returns a random bearer token stored in memory;
this is **not JWT**. Restarting the API invalidates tokens. The browser stores the
active token in sessionStorage.

| Method | Endpoint | Purpose |
| --- | --- | --- |
| POST | `/api/auth/signin` | Exchange credentials for a token |
| POST | `/api/auth/signout` | Revoke the current token |
| POST | `/query` | JSON or SSE answer; accepts scope and format override |
| GET | `/health` | Qdrant and Ollama dependency checks; 503 when degraded |
| POST | `/conversation/new` | Create a conversation |
| GET / DELETE | `/conversation/{session_id}` | Read / clear a conversation |
| GET | `/conversations` | List stored conversations |

Example query body (send `Authorization: Bearer <token>` for staff access):

```json
{"query":"List all units in ML","scope":"student","stream":true,"top_k":20}
```

SSE event names are `status`, `result`, `error`, and `done`. The `answer` field in
JSON/result responses is a JSON-encoded structured answer, alongside `sources`,
`intent`, `chunks_used`, and `metadata`.

## Verification and limits

```powershell
.\venv\Scripts\python.exe -m pytest
.\venv\Scripts\python.exe -m pip check
.\health_check.ps1
```

Tests run without downloading models or contacting an LLM. Live checks need the
services. Startup checks Qdrant/Ollama, loads embedding/reranking models, clears
answer caches, and builds collection-specific BM25 indexes. Restart the API after
indexing to refresh BM25 and cached answers. First model download/loading can take
several minutes; response speed depends on the PC and prompt size.

This demo has no token expiry, HTTPS, user database, or conversation ownership
checks. Conversation endpoints are not authenticated. Rate limiting is per IP
(20 queries/minute); up to three answer/condensation LLM calls run concurrently.
Gemini's health check does not verify its remote credentials. Answers and lexical
grounding scores need human review; no accuracy, capacity, or latency benchmark is
claimed. See [contributing](md_files/CONTRIBUTING.md).
