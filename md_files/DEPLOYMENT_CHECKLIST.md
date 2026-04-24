# ClassAI Deployment Checklist

Use this checklist to verify a successful ClassAI deployment.

## Pre-Deployment

### System Requirements
- [ ] Docker Desktop installed and running
- [ ] Ollama installed (https://ollama.ai)
- [ ] 8GB+ RAM available
- [ ] 10GB+ free disk space

### Verify Prerequisites
```bash
docker --version
docker compose version

ollama --version
ollama list

# Disk space
df -h          # Linux/macOS
Get-PSDrive    # Windows PowerShell
```

## Initial Setup

### 1. Clone Repository
- [ ] Repository cloned and navigated into
```bash
git clone <repository-url>
cd ClassAI
```

### 2. Pull Ollama Models
- [ ] `gemma3:12b` pulled
- [ ] `bge-m3` pulled
```bash
ollama pull gemma3:12b
ollama pull bge-m3
ollama list  # verify both present
```

### 3. Environment Configuration
- [ ] `.env.docker` reviewed
- [ ] Demo credentials noted (update if needed)
- [ ] `QDRANT_URL=http://qdrant:6333` (Docker service name)
- [ ] `OLLAMA_BASE_URL=http://host.docker.internal:11434`

### 4. Start Services
- [ ] All containers started
- [ ] Health checks passing
```bash
docker-compose up -d
docker-compose ps
docker-compose logs -f faculty_api
```

## Data Indexing

### Faculty Documents
- [ ] PDFs placed in `faculty_part/data/raw/`
- [ ] `faculty_part/data/metadata.json` updated
- [ ] Indexing completed (PyMuPDF + Tesseract OCR pipeline)
```bash
docker-compose exec faculty_api python scripts/ingest_new.py
```

### Student Documents
- [ ] Markdown syllabi in `student_part/data/syllabus/`
- [ ] Markdown question papers in `student_part/data/question_papers/`
- [ ] Indexing completed (LangChain pipeline)
```bash
docker-compose --profile indexing run --rm student_indexer
```

### Verify Collections
- [ ] Open Qdrant dashboard: http://localhost:6334
- [ ] `faculty_chunks` collection exists with vectors
- [ ] `academic_rag` collection exists with vectors
- [ ] BM25 index files present in `faculty_part/bm25_index/`

## Service Verification

### Docker Services
- [ ] `classai_qdrant` running — ports 6333 (REST), 6334 (UI)
- [ ] `classai_faculty_api` running — port 8000
- [ ] All containers show healthy status
```bash
docker-compose ps
docker stats --no-stream
```

### Volumes
- [ ] `qdrant_data` — vector database storage
- [ ] `faculty_cache` — DiskCache query cache
- [ ] `faculty_bm25` — BM25 index files
- [ ] `faculty_conversations` — chat history
- [ ] `faculty_logs` — application logs
- [ ] `hf_cache` — HuggingFace model cache
```bash
docker volume ls | grep classai
```

### Network
- [ ] `classai_network` bridge network created
- [ ] Faculty API can reach Qdrant via service name
```bash
docker network inspect classai_network
```

## Functional Testing

### Health Checks
```bash
curl http://localhost:8000/health
curl http://localhost:6333/health
```

### UI Testing
- [ ] Homepage loads: http://localhost:8000
- [ ] Sign-in page works: http://localhost:8000/signin
- [ ] Login with `student@nmims.edu / demo123`
- [ ] Login with `faculty@nmims.edu / demo123`
- [ ] Login with `admin@nmims.edu / demo123`
- [ ] Chat interface loads: http://localhost:8000/chat
- [ ] Query sends and streams response via SSE
- [ ] Sources/citations displayed in response
- [ ] Scope selector works (faculty/admin roles)

### Test Queries
- [ ] Student: `"List all units in Machine Learning"`
- [ ] Student: `"Course Outcomes of CS"`
- [ ] Faculty: `"What is the leave policy?"`
- [ ] Faculty: `"How do I apply for research grants?"`
- [ ] Abbreviation expansion: `"ML syllabus"` → expands to Machine Learning
- [ ] Scope switching: student / faculty / both

### API Testing
- [ ] Swagger docs: http://localhost:8000/docs
- [ ] Auth endpoint: `POST /api/auth/signin`
- [ ] Query endpoint: `POST /query` with Bearer token
- [ ] Streaming response works end-to-end

## Performance Verification

| Metric | Target | Result |
|--------|--------|--------|
| Cold query | < 5s | |
| Warm query (cached) | < 3s | |
| Streaming starts | < 2s | |
| No timeout errors | ✓ | |

```bash
docker stats  # monitor resource usage
```

## Security Review

### Demo Environment
- [ ] Demo credentials documented and shared with team
- [ ] Team understands this is demo-only auth (in-memory tokens)
- [ ] Rate limiting active (per-IP)

### Production Preparation Checklist
- [ ] Replace in-memory tokens with Redis/database
- [ ] Implement JWT with expiration and refresh
- [ ] Add HTTPS/TLS termination
- [ ] Use proper user database (not .env)
- [ ] Add input sanitization and validation
- [ ] Configure CORS policies
- [ ] Add audit logging
- [ ] Use secrets management (Vault, AWS Secrets Manager)
- [ ] Add per-user rate limiting
- [ ] Implement session timeout

## Backup & Recovery

### Initial Backup
```bash
# Qdrant vector data
docker run --rm -v classai_qdrant_data:/data -v $(pwd):/backup \
  alpine tar czf /backup/qdrant_backup.tar.gz -C /data .

# Config backup
cp .env.docker .env.docker.backup
```

### Recovery Test
- [ ] Restore procedure tested
- [ ] Data integrity verified after restore
- [ ] Services restart cleanly

## Documentation & Support

- [ ] README.md reviewed and shared with team
- [ ] Demo credentials documented
- [ ] Access URLs documented
- [ ] Troubleshooting guide reviewed
- [ ] Support contact established

## Go-Live Checklist

- [ ] All services running and healthy
- [ ] All test queries returning correct results
- [ ] Performance within targets
- [ ] Security review complete
- [ ] Backup completed and tested
- [ ] Users trained / demo conducted
- [ ] Support standing by

## Post-Launch Monitoring

### Week 1
- [ ] Daily health checks (`docker-compose ps`)
- [ ] Monitor resource usage (`docker stats`)
- [ ] Review logs for errors (`docker-compose logs -f`)
- [ ] Collect user feedback

### Month 1
- [ ] Review performance metrics
- [ ] Analyze usage patterns
- [ ] Update documents/abbreviations as needed
- [ ] Plan scaling if needed

## Troubleshooting

**Services won't start:**
```bash
docker-compose down
docker-compose up -d --build
docker-compose logs -f
```

**Port conflicts:**
```bash
netstat -ano | findstr :8000   # Windows
lsof -i :8000                  # Linux/macOS
# Then update ports in docker-compose.yml
```

**Ollama not accessible:**
```bash
ollama serve
curl http://localhost:11434/api/tags
```

**Data not persisting:**
```bash
docker volume ls
docker volume inspect classai_qdrant_data
```

**Slow embeddings:**
- Enable GPU (CUDA) if available — ~5x speedup
- Reduce batch size in ingestion scripts
- Check `hf_cache` volume is mounted (avoids re-downloading models)

---

**Deployment Date:** _______________
**Deployed By:** _______________
**Verified By:** _______________

**Stack**: Python 3.11 · FastAPI 0.109 · Qdrant · BAAI/bge-m3 · Gemma3:12b · Docker Compose 3.8
