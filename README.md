# ClassAI - NMIMS Knowledge Assistant

> AI-powered institutional knowledge assistant with role-scoped RAG for faculty and students

ClassAI is a production-ready RAG (Retrieval-Augmented Generation) system that provides instant access to NMIMS institutional knowledge including policies, syllabi, question papers, and academic guidelines. Built with hybrid search, cross-encoder reranking, and role-based access control.

## Features

### Core Capabilities
- **Hybrid RAG System**: Dense (semantic) + BM25 (keyword) + BGE cross-encoder reranking
- **Role-Based Access Control**: Student, Faculty, and Admin roles with scoped data access
- **Multi-Collection Support**: Separate Qdrant collections for faculty resources and student materials
- **Structured JSON Responses**: Formatted answers with citations and source links
- **Conversation History**: Session-based chat with context preservation
- **Query Intelligence**: Automatic abbreviation expansion, intent detection, and query routing

### Advanced Features
- **Metadata Filtering**: Comprehensive listing queries (e.g., "list all units in ML")
- **Abbreviation Expansion**: CS → Cyber Security, ML → Machine Learning, etc.
- **Scope Selection**: Query student/faculty/both collections simultaneously
- **Source Attribution**: Every answer includes document references
- **Caching**: Disk-based query result caching for improved performance
- **Rate Limiting**: Per-IP request throttling
- **Streaming Responses**: Server-Sent Events for real-time answer streaming

## Architecture

```
ClassAI/
├── faculty_part/          # Main application (runtime + faculty data)
│   ├── src/
│   │   ├── api/          # FastAPI endpoints
│   │   ├── retrieval/    # Hybrid search + reranking pipeline
│   │   ├── generation/   # LLM answer generation
│   │   ├── ingestion/    # Document processing pipeline
│   │   ├── chunking/     # Semantic multi-level chunking
│   │   └── utils/        # Shared utilities
│   ├── frontend/         # Web UI (HTML/CSS/JS)
│   ├── config/           # Chunking & retrieval config
│   ├── data/             # Faculty documents (PDFs)
│   └── Dockerfile
│
├── student_part/         # Student data ingestion service
│   ├── ingest/           # LangChain-based indexing pipeline
│   ├── rag/              # RAG pipeline modules
│   ├── src/              # Core utilities
│   ├── data/
│   │   ├── syllabus/     # Course syllabi (Markdown)
│   │   └── question_papers/  # Exam papers (Markdown)
│   └── Dockerfile
│
├── docker-compose.yml    # Complete stack orchestration
├── requirements.txt      # Unified Python dependencies
├── .env.local            # Local development config
└── .env.docker           # Docker deployment config
```

## Technology Stack

### Backend
| Component | Technology | Version |
|-----------|-----------|---------|
| API Framework | FastAPI | 0.109.0 |
| ASGI Server | Uvicorn | 0.27.0 |
| Data Validation | Pydantic | 2.5.0 |
| Runtime | Python | 3.11 |

### AI / ML
| Component | Technology | Version |
|-----------|-----------|---------|
| LLM | Ollama + Gemma3:12b | latest |
| LLM Orchestration | LangChain | 0.1.0+ |
| Dense Embeddings | BAAI/bge-m3 (1024-dim) | via sentence-transformers 2.3.1 |
| Cross-Encoder Reranker | BAAI/bge-reranker-v2-m3 | via FlagEmbedding 1.2.10 |
| Fast Inference | FastEmbed | 0.4.0 |
| Deep Learning | PyTorch | 2.1.2 |
| Transformers | HuggingFace Transformers | 4.36.0 |

### Search & Retrieval
| Component | Technology | Version |
|-----------|-----------|---------|
| Vector Database | Qdrant | latest (Docker) |
| Qdrant Client | qdrant-client | 1.9.0 |
| Sparse Retrieval | BM25Okapi (rank-bm25) | 0.2.2 |
| Tokenization | NLTK | 3.8.1 |
| Token Counting | tiktoken | 0.6.0+ |

### Document Processing
| Component | Technology | Version |
|-----------|-----------|---------|
| PDF Extraction | PyMuPDF | 1.24.0+ |
| PDF Manipulation | PyPDF | 3.17.4 |
| OCR | Tesseract + pytesseract | 0.3.10 |
| Image Processing | Pillow | 10.3.0+ |
| PDF to Image | pdf2image | 1.17.0+ |
| Excel | openpyxl | 3.1.2 |

### Caching & Performance
| Component | Technology | Version |
|-----------|-----------|---------|
| Disk Cache | DiskCache | 5.6.3 |
| Distributed Cache | Redis (optional) | 5.0.1 |

### Security
| Component | Technology | Version |
|-----------|-----------|---------|
| Password Hashing | bcrypt | 4.1.2 |
| Auth | Bearer token (in-memory, demo) | — |

### Frontend
| Component | Technology |
|-----------|-----------|
| UI | Vanilla JavaScript (no framework) |
| Markup | HTML5 |
| Styling | CSS3 |
| Streaming | Server-Sent Events (SSE) |
| Icons | Lucide Icons (CDN) |
| Typography | FontShare (CDN) |

### Infrastructure
| Component | Technology |
|-----------|-----------|
| Containerization | Docker + Docker Compose 3.8 |
| System Deps (faculty) | Tesseract OCR, Poppler |
| LLM Inference | Ollama (host-based, port 11434) |

## Quick Start

### Prerequisites

```
- Docker & Docker Compose
- Ollama (https://ollama.ai)
- 8GB+ RAM
- 10GB+ free disk space
- (Optional) CUDA-capable GPU for faster embeddings
```

### 1. Clone Repository

```bash
git clone <repository-url>
cd ClassAI
```

### 2. Install Ollama Models

```bash
ollama pull gemma3:12b
ollama pull bge-m3
ollama list  # verify
```

### 3. Start the Stack

```bash
docker-compose up -d
docker-compose logs -f faculty_api
```

This starts:
- **Qdrant** vector database (ports 6333, 6334)
- **Faculty API** server (port 8000)

### 4. Index Documents

```bash
# Faculty documents
docker-compose exec faculty_api python scripts/ingest_new.py

# Student documents
docker-compose --profile indexing run --rm student_indexer
```

### 5. Access the App

| URL | Description |
|-----|-------------|
| http://localhost:8000 | Homepage |
| http://localhost:8000/chat | Chat interface |
| http://localhost:8000/signin | Sign in |
| http://localhost:8000/docs | API docs (Swagger) |
| http://localhost:6334 | Qdrant dashboard |

## Demo Credentials

| Role | Email | Password | Access |
|------|-------|----------|--------|
| Student | student@nmims.edu | demo123 | Student collection only |
| Faculty | faculty@nmims.edu | demo123 | Both collections + scope selector |
| Admin | admin@nmims.edu | demo123 | Full access, all scopes |

## Usage Examples

### Student Queries
```
"List all units in Machine Learning"
"Course Outcomes of CS"
"What topics are covered in Unit 2 of ML?"
"Show me question papers for Cyber Security"
```

### Faculty Queries
```
"What is the leave policy?"
"How do I apply for research grants?"
"Tell me about the Academic Guidelines"
"What forms do I need for sabbatical leave?"
```

### Scope Selection
- **Student**: Queries only student collection (syllabi, question papers)
- **Faculty**: Queries only faculty collection (policies, forms, guidelines)
- **Both**: Queries both collections with RRF merging

## Configuration

### Environment Files

| File | Purpose |
|------|---------|
| `.env.docker` | Docker deployment (used by docker-compose) |
| `.env.local` | Local development (without Docker) |
| `.env.example` | Template for new deployments |

Key difference: Docker uses service names (`http://qdrant:6333`), local uses `localhost`.

### Key Environment Variables

```bash
# LLM
LLM_PROVIDER=ollama
LLM_MODEL=gemma3:12b
OLLAMA_BASE_URL=http://host.docker.internal:11434  # Docker
# OLLAMA_BASE_URL=http://localhost:11434           # Local

# Embeddings
EMBEDDING_MODEL=BAAI/bge-m3
RERANKER_MODEL=BAAI/bge-reranker-v2-m3

# Vector DB
QDRANT_URL=http://qdrant:6333                      # Docker
# QDRANT_URL=http://localhost:6333                 # Local
FACULTY_COLLECTION_NAME=faculty_chunks
STUDENT_COLLECTION_NAME=academic_rag
```

### Retrieval Parameters (`faculty_part/config/chunking_config.py`)

```python
TOP_K_INITIAL = 20      # Hybrid search candidates
TOP_K_RERANKED = 15     # After cross-encoder reranking
MAX_LEVEL2_TOKENS = 980 # Max tokens per Level 2 chunk
OVERLAP_TOKENS = 50     # Chunk overlap

INTENT_CHUNK_LIMITS = {
    "lookup": 15,
    "topic_search": 25,
    "procedure": 20,
    "general": 20,
}
```

## Docker Commands

```bash
# Start / stop
docker-compose up -d
docker-compose down

# Logs
docker-compose logs -f
docker-compose logs -f faculty_api

# Rebuild after code changes
docker-compose up -d --build

# Index documents
docker-compose exec faculty_api python scripts/ingest_new.py
docker-compose --profile indexing run --rm student_indexer

# Shell access
docker-compose exec faculty_api bash

# Check database
docker-compose exec faculty_api python check_db.py
```

### Volume Management

```bash
docker volume ls

# Backup Qdrant data
docker run --rm -v classai_qdrant_data:/data -v $(pwd):/backup \
  alpine tar czf /backup/qdrant_backup.tar.gz -C /data .

# Restore Qdrant data
docker run --rm -v classai_qdrant_data:/data -v $(pwd):/backup \
  alpine tar xzf /backup/qdrant_backup.tar.gz -C /data

# Remove all volumes (WARNING: deletes all data)
docker-compose down -v
```

## Local Development (Without Docker)

```bash
# 1. Create virtual environment
python -m venv venv
venv\Scripts\activate     # Windows
# source venv/bin/activate  # Linux/Mac

# 2. Install dependencies
pip install -r requirements.txt

# 3. Start Qdrant only
docker-compose up -d qdrant

# 4. Configure environment
cp .env.local faculty_part/.env
cp .env.local student_part/.env

# 5. Index documents
cd faculty_part && python scripts/ingest_new.py
cd ../student_part && python ingest/index.py

# 6. Start server
cd faculty_part
python -m uvicorn src.api.main:app --reload --host 0.0.0.0 --port 8000
```

## API Reference

### Authentication

**POST /api/auth/signin**
```json
{ "email": "admin@nmims.edu", "password": "demo123" }
```

### Query Endpoint

**POST /query**
```json
{
  "query": "List all units in Machine Learning",
  "scope": "student",
  "session_id": "uuid",
  "stream": true,
  "top_k": 20
}
```

Headers: `Authorization: Bearer <token>`

Response: Server-Sent Events stream
```
data: {"status": "retrieval", "message": "Searching..."}
data: {"status": "generation", "message": "Generating answer..."}
data: {"answer": {...}, "sources": [...]}
```

## Performance

| Operation | Time | Notes |
|-----------|------|-------|
| Query (cold) | ~2–3s | First query after restart |
| Query (warm) | ~1–2s | With disk cache |
| Embedding (CPU) | ~100ms/chunk | BAAI/bge-m3 |
| Embedding (GPU) | ~20ms/chunk | CUDA acceleration |
| Reranking | ~50ms | 15 candidates |
| LLM Generation | ~1–2s | Streaming |

## Troubleshooting

**"Connection refused" to Qdrant**
```bash
docker-compose ps
docker-compose restart qdrant
docker-compose logs qdrant
```

**"Connection refused" to Ollama**
```bash
ollama serve
curl http://localhost:11434/api/tags
```

**Faculty API won't start**
```bash
docker-compose logs faculty_api
docker-compose up -d --build faculty_api
```

**Port already in use**
```bash
# Edit docker-compose.yml
ports:
  - "8001:8000"
```

**Enable debug logging**
```bash
# .env.docker
DEBUG=True
LOG_LEVEL=DEBUG
docker-compose restart
```

## Security Notes

> Current implementation is for development/demo only.

Before production:
- [ ] Replace in-memory tokens with Redis/database
- [ ] Implement JWT with expiration and refresh
- [ ] Add HTTPS/TLS
- [ ] Use a proper user database
- [ ] Add input sanitization
- [ ] Implement proper CORS policies
- [ ] Add audit logging
- [ ] Use secrets management (Vault, AWS Secrets Manager)
- [ ] Add per-user rate limiting
- [ ] Implement session timeout

## System Requirements

| | Minimum | Recommended |
|--|---------|-------------|
| CPU | 4 cores | 8+ cores |
| RAM | 8 GB | 16 GB |
| Disk | 10 GB | 20 GB SSD |
| GPU | — | CUDA-capable |
| OS | Windows 10+, macOS 10.15+, Ubuntu 20.04+ | — |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

**Adding faculty documents:**
1. Place PDFs in `faculty_part/data/raw/`
2. Update `faculty_part/data/metadata.json`
3. Run: `docker-compose exec faculty_api python scripts/ingest_new.py`

**Adding student documents:**
1. Place Markdown files in `student_part/data/syllabus/` or `student_part/data/question_papers/`
2. Run: `docker-compose --profile indexing run --rm student_indexer`

**Adding abbreviations** (`faculty_part/src/retrieval/scope_router.py`):
```python
abbreviations = {
    r'\bCS\b': 'Cyber Security',
    r'\bML\b': 'Machine Learning',
    r'\bYOUR_ABBR\b': 'Full Name',
}
```

## Acknowledgments

- [BAAI](https://huggingface.co/BAAI) for BGE embedding and reranker models
- [Qdrant](https://qdrant.tech) for the vector database
- [Ollama](https://ollama.ai) for local LLM inference
- [LangChain](https://langchain.com) for LLM orchestration

---

**Version**: 2.0.0 | **Last Updated**: April 2026 | **Status**: Production-Ready (Docker)
