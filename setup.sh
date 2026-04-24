#!/bin/bash

# ============================================================================
# ClassAI Setup Script
# ============================================================================

set -e

echo "============================================================================"
echo "ClassAI - Setup Script"
echo "============================================================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Docker is installed
echo "Checking prerequisites..."
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker is not installed${NC}"
    echo "Please install Docker from https://www.docker.com/products/docker-desktop"
    exit 1
fi
echo -e "${GREEN}✓ Docker is installed${NC}"

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}✗ Docker Compose is not installed${NC}"
    echo "Please install Docker Compose"
    exit 1
fi
echo -e "${GREEN}✓ Docker Compose is installed${NC}"

# Check if Ollama is installed
if ! command -v ollama &> /dev/null; then
    echo -e "${YELLOW}⚠ Ollama is not installed${NC}"
    echo "Please install Ollama from https://ollama.ai"
    echo "After installation, run:"
    echo "  ollama pull gemma3:12b"
    echo "  ollama pull bge-m3"
    exit 1
fi
echo -e "${GREEN}✓ Ollama is installed${NC}"

# Check if Ollama models are available
echo ""
echo "Checking Ollama models..."
if ! ollama list | grep -q "gemma3:12b"; then
    echo -e "${YELLOW}⚠ Model gemma3:12b not found${NC}"
    echo "Pulling gemma3:12b..."
    ollama pull gemma3:12b
fi
echo -e "${GREEN}✓ gemma3:12b is available${NC}"

if ! ollama list | grep -q "bge-m3"; then
    echo -e "${YELLOW}⚠ Model bge-m3 not found${NC}"
    echo "Pulling bge-m3..."
    ollama pull bge-m3
fi
echo -e "${GREEN}✓ bge-m3 is available${NC}"

# Start Docker services
echo ""
echo "Starting Docker services..."
docker-compose up -d

# Wait for services to be healthy
echo ""
echo "Waiting for services to be ready..."
sleep 10

# Check if Qdrant is healthy
if curl -f http://localhost:6333/readyz &> /dev/null; then
    echo -e "${GREEN}✓ Qdrant is healthy${NC}"
else
    echo -e "${RED}✗ Qdrant is not responding${NC}"
    echo "Check logs: docker-compose logs qdrant"
    exit 1
fi

# Check if Faculty API is healthy
if curl -f http://localhost:8000/health &> /dev/null; then
    echo -e "${GREEN}✓ Faculty API is healthy${NC}"
else
    echo -e "${YELLOW}⚠ Faculty API is starting up...${NC}"
    echo "This may take a minute. Check logs: docker-compose logs faculty_api"
fi

echo ""
echo "============================================================================"
echo "Setup Complete!"
echo "============================================================================"
echo ""
echo "Next steps:"
echo ""
echo "1. Index faculty documents:"
echo "   docker-compose exec faculty_api python scripts/ingest_new.py"
echo ""
echo "2. Index student documents:"
echo "   docker-compose --profile indexing run --rm student_indexer"
echo ""
echo "3. Access the application:"
echo "   - Homepage: http://localhost:8000"
echo "   - Chat: http://localhost:8000/chat"
echo "   - API Docs: http://localhost:8000/docs"
echo "   - Qdrant UI: http://localhost:6334"
echo ""
echo "4. Login credentials:"
echo "   - Student: student@nmims.edu / demo123"
echo "   - Faculty: faculty@nmims.edu / demo123"
echo "   - Admin: admin@nmims.edu / demo123"
echo ""
echo "============================================================================"
