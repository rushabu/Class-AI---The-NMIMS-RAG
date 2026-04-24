# ClassAI - Quick Start Guide

Get ClassAI up and running in 5 minutes!

## Prerequisites

Before you begin, make sure you have:

1. **Docker Desktop** installed ([Download](https://www.docker.com/products/docker-desktop))
2. **Ollama** installed ([Download](https://ollama.ai))
3. At least **8GB RAM** and **10GB free disk space**

## Installation Steps

### Option 1: Automated Setup (Recommended)

**Linux/macOS:**
```bash
chmod +x setup.sh
./setup.sh
```

**Windows (PowerShell):**
```powershell
.\setup.ps1
```

The script will:
- Check prerequisites
- Pull required Ollama models
- Start Docker services
- Verify everything is working

### Option 2: Manual Setup

#### 1. Install Ollama Models

```bash
ollama pull gemma3:12b
ollama pull bge-m3
```

#### 2. Start Docker Services

```bash
docker-compose up -d
```

#### 3. Wait for Services

```bash
# Check if services are ready
docker-compose ps

# View logs
docker-compose logs -f
```

## Index Documents

### Faculty Documents

```bash
docker-compose exec faculty_api python scripts/ingest_new.py
```

This will index all PDFs in `faculty_part/data/raw/`.

### Student Documents

```bash
docker-compose --profile indexing run --rm student_indexer
```

This will index all markdown files in `student_part/data/syllabus/` and `student_part/data/question_papers/`.

## Access the Application

Open your browser and navigate to:

- **Homepage**: http://localhost:8000
- **Chat Interface**: http://localhost:8000/chat
- **Sign In**: http://localhost:8000/signin
- **API Documentation**: http://localhost:8000/docs
- **Qdrant Dashboard**: http://localhost:6334

## Login

Use these demo credentials:

| Role | Email | Password |
|------|-------|----------|
| Student | student@nmims.edu | demo123 |
| Faculty | faculty@nmims.edu | demo123 |
| Admin | admin@nmims.edu | demo123 |

## Try Some Queries

### For Students
- "List all units in Machine Learning"
- "What are the Course Outcomes of Cyber Security?"
- "Show me question papers for ML"

### For Faculty
- "What is the leave policy?"
- "How do I apply for research grants?"
- "Tell me about the Academic Guidelines"

## Common Commands

```bash
# View logs
docker-compose logs -f

# Restart a service
docker-compose restart faculty_api

# Stop all services
docker-compose down

# Rebuild after code changes
docker-compose up -d --build

# Check service health
curl http://localhost:8000/health
curl http://localhost:6333/health
```

## Troubleshooting

### Services won't start

```bash
# Check Docker is running
docker ps

# Check logs
docker-compose logs

# Restart services
docker-compose restart
```

### Can't connect to Ollama

```bash
# Make sure Ollama is running
ollama serve

# Test connection
curl http://localhost:11434/api/tags
```

### Port already in use

Edit `docker-compose.yml` and change the port:

```yaml
ports:
  - "8001:8000"  # Use 8001 instead of 8000
```

### Out of memory

Increase Docker memory limit in Docker Desktop settings (Preferences → Resources → Memory).

## Next Steps

1. Read the full [README.md](README.md) for detailed documentation
2. Explore the API at http://localhost:8000/docs
3. Add your own documents to `faculty_part/data/raw/` or `student_part/data/`
4. Customize configuration in `.env.docker`

## Need Help?

- Check the [README.md](README.md) for detailed documentation
- View logs: `docker-compose logs -f`
- Check service status: `docker-compose ps`
- Create a GitHub issue with error details

---

**That's it! You're ready to use ClassAI.** 🎉
