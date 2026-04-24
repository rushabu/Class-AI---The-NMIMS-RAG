# Contributing to ClassAI

Thanks for your interest in contributing! Here's everything you need to get started.

## Prerequisites

- Docker & Docker Compose
- Ollama with models: `gemma3:12b` and `bge-m3`
- Git
- Python 3.11+ (for local development)

## Setup

```bash
git clone https://github.com/YOUR_USERNAME/ClassAI.git
cd ClassAI

# Start services
docker-compose up -d

# Index sample data
docker-compose exec faculty_api python scripts/ingest_new.py
docker-compose --profile indexing run --rm student_indexer
```

## Project Structure

```
ClassAI/
├── faculty_part/
│   ├── src/
│   │   ├── api/          # FastAPI routes and endpoints
│   │   ├── retrieval/    # Hybrid search + reranking pipeline
│   │   ├── generation/   # LLM answer generation
│   │   ├── ingestion/    # Document processing pipeline
│   │   ├── chunking/     # Semantic multi-level chunking
│   │   └── utils/        # Shared utilities
│   ├── frontend/         # Web UI (HTML/CSS/JS)
│   ├── scripts/          # Utility scripts
│   ├── config/           # Chunking & retrieval config
│   └── data/             # Faculty documents (PDFs)
├── student_part/
│   ├── ingest/           # LangChain-based indexing pipeline
│   ├── rag/              # RAG pipeline modules
│   ├── src/              # Core utilities
│   └── data/             # Student documents (Markdown)
├── docker-compose.yml
└── requirements.txt      # Unified Python dependencies
```

## Tech Stack

- **Backend**: FastAPI 0.109.0, Uvicorn 0.27.0, Pydantic 2.5.0, Python 3.11
- **AI/ML**: Ollama (Gemma3:12b), BAAI/bge-m3 embeddings, BAAI/bge-reranker-v2-m3, PyTorch 2.1.2, Transformers 4.36.0, sentence-transformers 2.3.1, FlagEmbedding 1.2.10, FastEmbed 0.4.0
- **Search**: Qdrant (vector DB), BM25Okapi (rank-bm25 0.2.2), NLTK 3.8.1
- **LLM Orchestration**: LangChain 0.1.0+, langchain-ollama, langchain-qdrant
- **Document Processing**: PyMuPDF 1.24.0+, PyPDF 3.17.4, pytesseract 0.3.10, pdf2image, Pillow, openpyxl
- **Caching**: DiskCache 5.6.3, Redis 5.0.1 (optional)
- **Security**: bcrypt 4.1.2, Bearer token auth
- **Frontend**: Vanilla JS, HTML5, CSS3, Server-Sent Events, Lucide Icons, FontShare
- **Infrastructure**: Docker Compose 3.8, Tesseract OCR, Poppler

## Development Workflow

### 1. Create a Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Make Changes
- Follow code style guidelines below
- Add tests for new features
- Update documentation

### 3. Test
```bash
# Rebuild containers
docker-compose up -d --build

# Run tests
docker-compose exec faculty_api pytest tests/

# Manual health check
curl http://localhost:8000/health
```

### 4. Commit
```bash
git add .
git commit -m "feat: add your feature description"
git push origin feature/your-feature-name
```

## Commit Convention

We follow [Conventional Commits](https://www.conventionalcommits.org/):

| Prefix | Use for |
|--------|---------|
| `feat:` | New feature |
| `fix:` | Bug fix |
| `docs:` | Documentation changes |
| `style:` | Formatting, no logic change |
| `refactor:` | Code restructuring |
| `test:` | Adding/updating tests |
| `chore:` | Maintenance tasks |

## Code Style

### Python
- Follow PEP 8
- Use type hints
- Max line length: 100 characters
- Docstrings for all public functions and classes

```python
def process_document(doc_path: str, chunk_size: int = 1000) -> list[str]:
    """
    Process a document and split it into chunks.

    Args:
        doc_path: Path to the document
        chunk_size: Size of each chunk in tokens

    Returns:
        List of text chunks
    """
    pass
```

### JavaScript
- ES6+ features only
- `const`/`let`, never `var`
- Meaningful variable names
- Comments for complex logic

## Adding New Endpoints

1. Define route in `faculty_part/src/api/main.py`
2. Add request/response Pydantic models
3. Implement logic in the appropriate `src/` module
4. Add tests in `faculty_part/tests/`
5. Update API docs comment

```python
@app.post("/api/new-endpoint")
async def new_endpoint(request: NewRequest):
    """Description of what this endpoint does."""
    return {"result": "success"}
```

## Adding New Retrieval Features

1. Implement in `faculty_part/src/retrieval/`
2. Update config in `faculty_part/config/chunking_config.py`
3. Add tests
4. Update README retrieval parameters section

## Adding New Abbreviations

Edit `faculty_part/src/retrieval/scope_router.py`:
```python
abbreviations = {
    r'\bCS\b': 'Cyber Security',
    r'\bML\b': 'Machine Learning',
    r'\bYOUR_ABBR\b': 'Full Name',  # add here
}
```

## Adding Documents

**Faculty documents:**
1. Place PDFs in `faculty_part/data/raw/`
2. Update `faculty_part/data/metadata.json`
3. Re-index: `docker-compose exec faculty_api python scripts/ingest_new.py`

**Student documents:**
1. Place Markdown files in `student_part/data/syllabus/` or `student_part/data/question_papers/`
2. Re-index: `docker-compose --profile indexing run --rm student_indexer`

## Frontend Changes

1. Modify files in `faculty_part/frontend/`
2. Test in multiple browsers
3. Ensure keyboard navigation works
4. Test responsive design on mobile

## Bug Reports

Include:
- Clear description and steps to reproduce
- Expected vs actual behavior
- OS, Docker version, browser
- Relevant logs (`docker-compose logs faculty_api`)

## Security Issues

**Do not** create public issues for security vulnerabilities. Email [security@example.com] instead with:
- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

**Best practices:**
- Never commit secrets or API keys
- Use environment variables for all configuration
- Validate all user inputs
- Keep dependencies updated

## Code Review

- Keep PRs focused and small
- Ensure all tests pass before requesting review
- Respond to review comments promptly
- Reviewers: test changes locally, check for security issues

## Recognition

Contributors are recognized in the README contributors section and release notes.

---

Thank you for contributing to ClassAI!
