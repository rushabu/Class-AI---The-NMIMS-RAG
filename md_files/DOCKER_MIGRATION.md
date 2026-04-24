# Docker Migration Guide

Migrating from the old local Python setup to the Docker-based deployment.

## Why Docker?

The previous setup had Python version compatibility issues:
- Faculty part developed on Python 3.10
- Student part worked on Python 3.12/3.13
- Different laptops had different Python versions
- Dependency conflicts between parts

Docker solves this:
- Consistent Python 3.11 environment everywhere
- Isolated, reproducible dependencies
- Works on any machine with Docker
- Single `requirements.txt` for the whole project
- No virtual environment management

## What Changed

### File Structure

**Before:**
```
ClassAI/
├── faculty_part/
│   ├── docker-compose.yml  # Qdrant only
│   └── requirements.txt    # Faculty deps
├── student_part/
│   └── requirements.txt    # Student deps
└── Dockerfile              # Incomplete
```

**After:**
```
ClassAI/
├── docker-compose.yml      # Full stack (Qdrant + Faculty API + Student Indexer)
├── requirements.txt        # Unified dependencies (Python 3.11)
├── .env.docker             # Docker deployment config
├── .env.local              # Local development config
├── .env.example            # Template
├── faculty_part/
│   └── Dockerfile          # Faculty API container
└── student_part/
    └── Dockerfile          # Student indexer container
```

### Environment Variables

**Before:**
```bash
# faculty_part/.env
QDRANT_URL=http://host.docker.internal:6333  # incorrect for Docker networking
OLLAMA_BASE_URL=http://localhost:11434
```

**After:**
```bash
# .env.docker (Docker deployment)
QDRANT_URL=http://qdrant:6333                    # Docker service name
OLLAMA_BASE_URL=http://host.docker.internal:11434

# .env.local (local development)
QDRANT_URL=http://localhost:6333
OLLAMA_BASE_URL=http://localhost:11434
```

### Commands

**Before:**
```bash
# Start Qdrant only
cd faculty_part && docker-compose up -d

# Run API locally
python -m venv venv && source venv/bin/activate
pip install -r requirements.txt
python -m uvicorn src.api.main:app --reload

# Index student docs locally
cd student_part && python ingest/index.py
```

**After:**
```bash
# Start everything
docker-compose up -d

# Index documents
docker-compose exec faculty_api python scripts/ingest_new.py
docker-compose --profile indexing run --rm student_indexer
```

### Tech Stack (Unified)

| Component | Version |
|-----------|---------|
| Python | 3.11 (Docker slim) |
| FastAPI | 0.109.0 |
| Uvicorn | 0.27.0 |
| Pydantic | 2.5.0 |
| Qdrant Client | 1.9.0 |
| LangChain | 0.1.0+ |
| PyTorch | 2.1.2 |
| Transformers | 4.36.0 |
| sentence-transformers | 2.3.1 |
| FlagEmbedding | 1.2.10 |
| FastEmbed | 0.4.0 |
| rank-bm25 | 0.2.2 |
| PyMuPDF | 1.24.0+ |
| DiskCache | 5.6.3 |
| bcrypt | 4.1.2 |

## Migration Steps

### 1. Backup Your Data

```bash
# Qdrant vector data
cp -r faculty_part/qdrant_storage qdrant_backup

# Conversations
cp -r faculty_part/conversations conversations_backup

# BM25 index
cp -r faculty_part/bm25_index bm25_backup
```

### 2. Stop Old Services

```bash
# Stop any running uvicorn/python processes

# Stop old Qdrant-only compose
cd faculty_part
docker-compose down
cd ..
```

### 3. Pull Latest Code

```bash
git pull origin main
```

### 4. Pull Ollama Models (if not already done)

```bash
ollama pull gemma3:12b
ollama pull bge-m3
```

### 5. Start New Stack

```bash
docker-compose up -d
docker-compose logs -f faculty_api  # watch for startup
```

### 6. Restore Data (Optional)

If you want to keep existing indexed data:

```bash
docker-compose down

cp -r qdrant_backup/* faculty_part/qdrant_storage/
cp -r conversations_backup/* faculty_part/conversations/
cp -r bm25_backup/* faculty_part/bm25_index/

docker-compose up -d
```

### 7. Verify

```bash
curl http://localhost:8000/health
curl http://localhost:6333/health
# Open http://localhost:8000
```

## Troubleshooting Migration

**Old Qdrant port conflict (6333 already in use):**
```bash
docker ps -a | grep qdrant
docker stop <container_id> && docker rm <container_id>
```

**Old virtual environments causing confusion:**
```bash
# Remove them — Docker handles everything now
rm -rf venv faculty_part/venv student_part/venv
```

**Still getting Python version errors:**
```bash
# Make sure you're running via Docker, not directly
docker-compose up -d --build
docker-compose exec faculty_api python scripts/ingest_new.py  # not: python scripts/...
```

**Data not persisting after restart:**
```bash
docker volume ls | grep classai
# Should show: classai_qdrant_data, classai_faculty_cache, etc.
# If missing, volumes were deleted — re-index documents
```

**HuggingFace models re-downloading every restart:**
```bash
# Verify hf_cache volume is mounted
docker inspect classai_faculty_api | grep hf_cache
```

## Rollback Plan

If you need to revert to the old local setup:

```bash
# 1. Stop Docker services
docker-compose down

# 2. Checkout old version
git checkout v1.0.0

# 3. Start Qdrant only
cd faculty_part && docker-compose up -d

# 4. Run API locally
python -m venv venv
source venv/bin/activate  # or venv\Scripts\activate on Windows
pip install -r requirements.txt
python -m uvicorn src.api.main:app --reload
```

## Summary

| | Before | After |
|--|--------|-------|
| Python | 3.10 / 3.12 / 3.13 conflicts | 3.11 everywhere |
| Setup time | 30+ min (venv, deps, conflicts) | `docker-compose up -d` |
| Requirements | Duplicate files per part | Single root `requirements.txt` |
| Docker scope | Qdrant only | Full stack |
| Portability | Laptop-specific | Any Docker host |

---

Welcome to the Docker-based ClassAI deployment.
