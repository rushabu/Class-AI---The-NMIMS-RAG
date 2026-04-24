# ============================================================================
# ClassAI Setup Script (PowerShell)
# ============================================================================

Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "ClassAI - Setup Script" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is installed
Write-Host "Checking prerequisites..." -ForegroundColor Yellow
if (!(Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "X Docker is not installed" -ForegroundColor Red
    Write-Host "Please install Docker from https://www.docker.com/products/docker-desktop"
    exit 1
}
Write-Host "OK Docker is installed" -ForegroundColor Green

# Check if Docker Compose is installed
if (!(Get-Command docker-compose -ErrorAction SilentlyContinue)) {
    Write-Host "X Docker Compose is not installed" -ForegroundColor Red
    Write-Host "Please install Docker Compose"
    exit 1
}
Write-Host "OK Docker Compose is installed" -ForegroundColor Green

# Check if Ollama is installed
if (!(Get-Command ollama -ErrorAction SilentlyContinue)) {
    Write-Host "! Ollama is not installed" -ForegroundColor Yellow
    Write-Host "Please install Ollama from https://ollama.ai"
    Write-Host "After installation, run:"
    Write-Host "  ollama pull gemma3:12b"
    Write-Host "  ollama pull bge-m3"
    exit 1
}
Write-Host "OK Ollama is installed" -ForegroundColor Green

# Check if Ollama models are available
Write-Host ""
Write-Host "Checking Ollama models..." -ForegroundColor Yellow
$ollamaList = ollama list
if ($ollamaList -notmatch "gemma3:12b") {
    Write-Host "! Model gemma3:12b not found" -ForegroundColor Yellow
    Write-Host "Pulling gemma3:12b..."
    ollama pull gemma3:12b
}
Write-Host "OK gemma3:12b is available" -ForegroundColor Green

if ($ollamaList -notmatch "bge-m3") {
    Write-Host "! Model bge-m3 not found" -ForegroundColor Yellow
    Write-Host "Pulling bge-m3..."
    ollama pull bge-m3
}
Write-Host "OK bge-m3 is available" -ForegroundColor Green

# Start Docker services
Write-Host ""
Write-Host "Starting Docker services..." -ForegroundColor Yellow
docker-compose up -d

# Wait for services to be healthy
Write-Host ""
Write-Host "Waiting for services to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Check if Qdrant is healthy
try {
    $response = Invoke-WebRequest -Uri "http://localhost:6333/readyz" -UseBasicParsing -ErrorAction Stop
    Write-Host "OK Qdrant is healthy" -ForegroundColor Green
} catch {
    Write-Host "X Qdrant is not responding" -ForegroundColor Red
    Write-Host "Check logs: docker-compose logs qdrant"
    exit 1
}

# Check if Faculty API is healthy
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8000/health" -UseBasicParsing -ErrorAction Stop
    Write-Host "OK Faculty API is healthy" -ForegroundColor Green
} catch {
    Write-Host "! Faculty API is starting up..." -ForegroundColor Yellow
    Write-Host "This may take a minute. Check logs: docker-compose logs faculty_api"
}

Write-Host ""
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Index faculty documents:"
Write-Host "   docker-compose exec faculty_api python scripts/ingest_new.py"
Write-Host ""
Write-Host "2. Index student documents:"
Write-Host "   docker-compose --profile indexing run --rm student_indexer"
Write-Host ""
Write-Host "3. Access the application:"
Write-Host "   - Homepage: http://localhost:8000"
Write-Host "   - Chat: http://localhost:8000/chat"
Write-Host "   - API Docs: http://localhost:8000/docs"
Write-Host "   - Qdrant UI: http://localhost:6334"
Write-Host ""
Write-Host "4. Login credentials:"
Write-Host "   - Student: student@nmims.edu / demo123"
Write-Host "   - Faculty: faculty@nmims.edu / demo123"
Write-Host "   - Admin: admin@nmims.edu / demo123"
Write-Host ""
Write-Host "============================================================================" -ForegroundColor Cyan