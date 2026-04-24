# ClassAI Quick Reference Card

## 🚀 Essential Commands

### First Time Setup
```bash
# 1. Install Ollama models
ollama pull gemma3:12b
ollama pull bge-m3

# 2. Run setup (choose one)
./setup.sh          # Linux/macOS
.\setup.ps1         # Windows

# 3. Index documents
docker-compose exec faculty_api python scripts/ingest_new.py
docker-compose --profile indexing run --rm student_indexer
```

### Daily Operations
```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# View logs (all services)
docker-compose logs -f

# View logs (specific service)
docker-compose logs -f faculty_api
docker-compose logs -f qdrant

# Restart a service
docker-compose restart faculty_api

# Rebuild after code changes
docker-compose up -d --build
```

### Health Checks
```bash
# Run health check script
./health_check.sh   # Linux/macOS
.\health_check.ps1  # Windows

# Manual health checks
curl http://localhost:8000/health
curl http://localhost:6333/health
curl http://localhost:11434/api/tags

# Check service status
docker-compose ps

# Check resource usage
docker stats
```

### Indexing
```bash
# Index faculty documents
docker-compose exec faculty_api python scripts/ingest_new.py

# Index student documents
docker-compose --profile indexing run --rm student_indexer

# Check indexed data
curl http://localhost:6333/collections
```

### Troubleshooting
```bash
# View all logs
docker-compose logs

# View recent logs
docker-compose logs --tail=100

# Follow logs in real-time
docker-compose logs -f

# Check container status
docker-compose ps

# Restart everything
docker-compose restart

# Full rebuild
docker-compose down
docker-compose up -d --build

# Check volumes
docker volume ls

# Check networks
docker network ls
```

## 🌐 Access URLs

| Service | URL | Purpose |
|---------|-----|---------|
| Homepage | http://localhost:8000 | Main landing page |
| Chat | http://localhost:8000/chat | Chat interface |
| Sign In | http://localhost:8000/signin | Login page |
| API Docs | http://localhost:8000/docs | Swagger UI |
| Qdrant UI | http://localhost:6334 | Vector DB dashboard |
| Qdrant API | http://localhost:6333 | Vector DB API |
| Ollama | http://localhost:11434 | LLM API |

## 🔐 Demo Credentials

| Role | Email | Password | Access |
|------|-------|----------|--------|
| Student | student@nmims.edu | demo123 | Student collection only |
| Faculty | faculty@nmims.edu | demo123 | Both collections |
| Admin | admin@nmims.edu | demo123 | Full access |

## 📁 Important Directories

```
ClassAI/
├── faculty_part/
│   ├── data/raw/              ← Add faculty PDFs here
│   ├── data/metadata.json     ← Update after adding PDFs
│   ├── frontend/              ← Web UI files
│   └── src/                   ← Source code
│
├── student_part/
│   ├── data/syllabus/         ← Add syllabus markdown here
│   └── data/question_papers/  ← Add exam papers here
│
├── .env.docker                ← Docker configuration
└── .env.local                 ← Local configuration
```

## 🐳 Docker Commands

### Service Management
```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# Restart services
docker-compose restart

# View running services
docker-compose ps

# Remove everything (including volumes)
docker-compose down -v
```

### Container Access
```bash
# Access faculty API container
docker-compose exec faculty_api bash

# Access Qdrant container
docker-compose exec qdrant sh

# Run command in container
docker-compose exec faculty_api python check_db.py
```

### Volume Management
```bash
# List volumes
docker volume ls

# Inspect volume
docker volume inspect classai_qdrant_data

# Backup Qdrant data
docker run --rm -v classai_qdrant_data:/data -v $(pwd):/backup \
  alpine tar czf /backup/qdrant_backup.tar.gz -C /data .

# Restore Qdrant data
docker run --rm -v classai_qdrant_data:/data -v $(pwd):/backup \
  alpine tar xzf /backup/qdrant_backup.tar.gz -C /data
```

## 🔧 Configuration

### Environment Variables

**Docker (`.env.docker`):**
```bash
QDRANT_URL=http://qdrant:6333
OLLAMA_BASE_URL=http://host.docker.internal:11434
```

**Local (`.env.local`):**
```bash
QDRANT_URL=http://localhost:6333
OLLAMA_BASE_URL=http://localhost:11434
```

### Ports
- **8000**: Faculty API
- **6333**: Qdrant REST API
- **6334**: Qdrant Web UI
- **11434**: Ollama (host)

## 🧪 Testing

### Quick Tests
```bash
# Test API health
curl http://localhost:8000/health

# Test Qdrant
curl http://localhost:6333/health

# Test Ollama
curl http://localhost:11434/api/tags

# Test authentication
curl -X POST http://localhost:8000/api/auth/signin \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@nmims.edu","password":"demo123"}'
```

### Run Test Suite
```bash
# All tests
docker-compose exec faculty_api pytest tests/

# With coverage
docker-compose exec faculty_api pytest --cov=src tests/

# Specific test
docker-compose exec faculty_api pytest tests/test_retrieval.py
```

## 🐛 Common Issues

### Port Already in Use
```bash
# Find process using port
netstat -ano | findstr :8000  # Windows
lsof -i :8000                 # Linux/macOS

# Change port in docker-compose.yml
ports:
  - "8001:8000"  # Use 8001 instead
```

### Ollama Not Accessible
```bash
# Check Ollama is running
ollama list

# Start Ollama
ollama serve

# Test connection
curl http://localhost:11434/api/tags
```

### Services Won't Start
```bash
# Check logs
docker-compose logs

# Rebuild
docker-compose down
docker-compose up -d --build

# Check Docker is running
docker ps
```

### Data Not Persisting
```bash
# Check volumes exist
docker volume ls

# Recreate volumes
docker-compose down -v
docker-compose up -d
```

## 📚 Documentation

| Document | Purpose |
|----------|---------|
| README.md | Complete documentation |
| QUICKSTART.md | 5-minute setup |
| CONTRIBUTING.md | How to contribute |
| CHANGELOG.md | Version history |
| DOCKER_MIGRATION.md | Migration guide |
| PROJECT_SUMMARY.md | Project overview |
| DEPLOYMENT_CHECKLIST.md | Deployment guide |
| QUICK_REFERENCE.md | This file |

## 💡 Tips

### Performance
- Use GPU for faster embeddings
- Enable query caching
- Adjust `top_k` for speed vs accuracy
- Use streaming for better UX

### Development
- Use `--reload` for auto-restart during development
- Check logs frequently
- Use health checks before testing
- Keep Docker Desktop running

### Production
- Use `.env.docker` configuration
- Enable HTTPS/TLS
- Implement proper authentication
- Set up monitoring
- Regular backups

## 🎯 Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| Can't access UI | Check `docker-compose ps`, restart services |
| Slow responses | Check Ollama is running, check resources |
| No search results | Re-run indexing scripts |
| Login fails | Check demo credentials, check logs |
| Port conflict | Change ports in docker-compose.yml |
| Out of memory | Increase Docker memory limit |

## 📞 Getting Help

1. Check this quick reference
2. Review README.md
3. Check logs: `docker-compose logs -f`
4. Run health check: `./health_check.sh`
5. Check existing GitHub issues
6. Create new issue with error details

## ✅ Success Checklist

- [ ] Docker and Ollama installed
- [ ] Setup script completed
- [ ] All services running
- [ ] Health checks passing
- [ ] Documents indexed
- [ ] Can login and chat
- [ ] Responses working correctly

---

**Keep this file handy for quick reference!** 📌

For detailed information, see [README.md](README.md)
