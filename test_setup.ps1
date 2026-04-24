# ============================================================================
# ClassAI Setup Test Script
# ============================================================================

Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "ClassAI - Setup Test" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""

# Test Qdrant
Write-Host "Testing Qdrant..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:6333/readyz" -UseBasicParsing -ErrorAction Stop
    Write-Host "OK Qdrant is working: $($response.Content)" -ForegroundColor Green
} catch {
    Write-Host "X Qdrant failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Test Qdrant UI
Write-Host ""
Write-Host "Testing Qdrant UI..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:6334" -UseBasicParsing -ErrorAction Stop
    Write-Host "OK Qdrant UI is accessible" -ForegroundColor Green
} catch {
    Write-Host "X Qdrant UI failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Test Ollama
Write-Host ""
Write-Host "Testing Ollama..." -ForegroundColor Yellow
try {
    $response = Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -ErrorAction Stop
    $models = $response.models | Select-Object -ExpandProperty name
    Write-Host "OK Ollama is working with models:" -ForegroundColor Green
    foreach ($model in $models) {
        Write-Host "  - $model" -ForegroundColor Cyan
    }
} catch {
    Write-Host "X Ollama failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Test Faculty API (may still be starting)
Write-Host ""
Write-Host "Testing Faculty API..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8000/health" -UseBasicParsing -ErrorAction Stop
    Write-Host "OK Faculty API is working: $($response.Content)" -ForegroundColor Green
} catch {
    Write-Host "! Faculty API still starting (this is normal): $($_.Exception.Message)" -ForegroundColor Yellow
    Write-Host "  The API is downloading models on first run. This can take 5-10 minutes." -ForegroundColor Yellow
}

# Check Docker containers
Write-Host ""
Write-Host "Docker Container Status:" -ForegroundColor Yellow
docker-compose ps

Write-Host ""
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Test Summary" -ForegroundColor Green
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "If Qdrant and Ollama are working, the setup is successful!" -ForegroundColor Green
Write-Host "The Faculty API will be ready once it finishes downloading models." -ForegroundColor Yellow
Write-Host ""
Write-Host "You can:" -ForegroundColor Cyan
Write-Host "1. Access Qdrant UI at: http://localhost:6334" -ForegroundColor White
Write-Host "2. Monitor API logs with: docker-compose logs -f faculty_api" -ForegroundColor White
Write-Host "3. Test API later with: Invoke-WebRequest http://localhost:8000/health" -ForegroundColor White
Write-Host ""
Write-Host "============================================================================" -ForegroundColor Cyan