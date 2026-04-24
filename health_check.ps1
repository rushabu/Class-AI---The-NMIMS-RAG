# ============================================================================
# ClassAI Health Check Script (PowerShell)
# ============================================================================

Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "ClassAI - Health Check" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""

# Check Docker services
Write-Host "Checking Docker services..." -ForegroundColor Yellow
$dockerPs = docker-compose ps
if ($dockerPs -match "Up") {
    Write-Host "OK Docker services are running" -ForegroundColor Green
} else {
    Write-Host "X Docker services are not running" -ForegroundColor Red
    Write-Host "Start services with: docker-compose up -d"
    exit 1
}

# Check Qdrant
Write-Host ""
Write-Host "Checking Qdrant..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:6333/readyz" -UseBasicParsing -ErrorAction Stop
    Write-Host "OK Qdrant is healthy" -ForegroundColor Green
    
    # Check collections
    try {
        $collections = Invoke-RestMethod -Uri "http://localhost:6333/collections" -ErrorAction Stop
        if ($collections.result.collections.Count -gt 0) {
            Write-Host "  Collections:"
            foreach ($col in $collections.result.collections) {
                Write-Host "    - $($col.name)"
            }
        } else {
            Write-Host "  ! No collections found (run indexing)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "  ! Could not fetch collections" -ForegroundColor Yellow
    }
} catch {
    Write-Host "X Qdrant is not responding" -ForegroundColor Red
}

# Check Faculty API
Write-Host ""
Write-Host "Checking Faculty API..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8000/health" -UseBasicParsing -ErrorAction Stop
    Write-Host "OK Faculty API is healthy" -ForegroundColor Green
    Write-Host "  Status: $($response.Content)"
} catch {
    Write-Host "X Faculty API is not responding" -ForegroundColor Red
    Write-Host "  Check logs: docker-compose logs faculty_api"
}

# Check Ollama
Write-Host ""
Write-Host "Checking Ollama..." -ForegroundColor Yellow
try {
    $response = Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -ErrorAction Stop
    Write-Host "OK Ollama is running" -ForegroundColor Green
    
    # Check models
    $models = $response.models | Select-Object -ExpandProperty name
    if ($models -match "gemma3:12b") {
        Write-Host "  OK gemma3:12b is available" -ForegroundColor Green
    } else {
        Write-Host "  ! gemma3:12b not found" -ForegroundColor Yellow
        Write-Host "    Pull with: ollama pull gemma3:12b"
    }
    
    if ($models -match "bge-m3") {
        Write-Host "  OK bge-m3 is available" -ForegroundColor Green
    } else {
        Write-Host "  ! bge-m3 not found" -ForegroundColor Yellow
        Write-Host "    Pull with: ollama pull bge-m3"
    }
} catch {
    Write-Host "X Ollama is not running" -ForegroundColor Red
    Write-Host "  Start with: ollama serve"
}

# Check disk space
Write-Host ""
Write-Host "Checking disk space..." -ForegroundColor Yellow
$drive = Get-PSDrive -Name C
$freeGB = [math]::Round($drive.Free / 1GB, 2)
Write-Host "  Available: $freeGB GB"

# Check memory
Write-Host ""
Write-Host "Checking memory..." -ForegroundColor Yellow
$os = Get-CimInstance Win32_OperatingSystem
$totalGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
$freeGB = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
Write-Host "  Total: $totalGB GB, Available: $freeGB GB"

# Summary
Write-Host ""
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Health Check Complete" -ForegroundColor Green
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Access points:"
Write-Host "  - Homepage: http://localhost:8000"
Write-Host "  - Chat: http://localhost:8000/chat"
Write-Host "  - API Docs: http://localhost:8000/docs"
Write-Host "  - Qdrant UI: http://localhost:6334"
Write-Host ""
Write-Host "Useful commands:"
Write-Host "  - View logs: docker-compose logs -f"
Write-Host "  - Restart: docker-compose restart"
Write-Host "  - Stop: docker-compose down"
Write-Host ""