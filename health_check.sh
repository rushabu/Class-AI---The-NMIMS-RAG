#!/bin/bash

# ============================================================================
# ClassAI Health Check Script
# ============================================================================

echo "============================================================================"
echo "ClassAI - Health Check"
echo "============================================================================"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check Docker services
echo "Checking Docker services..."
if ! docker-compose ps | grep -q "Up"; then
    echo -e "${RED}✗ Docker services are not running${NC}"
    echo "Start services with: docker-compose up -d"
    exit 1
fi
echo -e "${GREEN}✓ Docker services are running${NC}"

# Check Qdrant
echo ""
echo "Checking Qdrant..."
if curl -f -s http://localhost:6333/readyz > /dev/null; then
    echo -e "${GREEN}✓ Qdrant is healthy${NC}"
    
    # Check collections
    collections=$(curl -s http://localhost:6333/collections | grep -o '"name":"[^"]*"' | cut -d'"' -f4)
    if [ -n "$collections" ]; then
        echo "  Collections:"
        echo "$collections" | while read -r col; do
            echo "    - $col"
        done
    else
        echo -e "${YELLOW}  ⚠ No collections found (run indexing)${NC}"
    fi
else
    echo -e "${RED}✗ Qdrant is not responding${NC}"
fi

# Check Faculty API
echo ""
echo "Checking Faculty API..."
if curl -f -s http://localhost:8000/health > /dev/null; then
    echo -e "${GREEN}✓ Faculty API is healthy${NC}"
    
    # Get API info
    api_info=$(curl -s http://localhost:8000/health)
    echo "  Status: $api_info"
else
    echo -e "${RED}✗ Faculty API is not responding${NC}"
    echo "  Check logs: docker-compose logs faculty_api"
fi

# Check Ollama
echo ""
echo "Checking Ollama..."
if curl -f -s http://localhost:11434/api/tags > /dev/null; then
    echo -e "${GREEN}✓ Ollama is running${NC}"
    
    # Check models
    if curl -s http://localhost:11434/api/tags | grep -q "gemma3:12b"; then
        echo -e "${GREEN}  ✓ gemma3:12b is available${NC}"
    else
        echo -e "${YELLOW}  ⚠ gemma3:12b not found${NC}"
        echo "    Pull with: ollama pull gemma3:12b"
    fi
    
    if curl -s http://localhost:11434/api/tags | grep -q "bge-m3"; then
        echo -e "${GREEN}  ✓ bge-m3 is available${NC}"
    else
        echo -e "${YELLOW}  ⚠ bge-m3 not found${NC}"
        echo "    Pull with: ollama pull bge-m3"
    fi
else
    echo -e "${RED}✗ Ollama is not running${NC}"
    echo "  Start with: ollama serve"
fi

# Check disk space
echo ""
echo "Checking disk space..."
df_output=$(df -h . | tail -1)
available=$(echo $df_output | awk '{print $4}')
echo "  Available: $available"

# Check memory
echo ""
echo "Checking memory..."
if command -v free &> /dev/null; then
    free -h | grep "Mem:" | awk '{print "  Total: " $2 ", Available: " $7}'
fi

# Summary
echo ""
echo "============================================================================"
echo "Health Check Complete"
echo "============================================================================"
echo ""
echo "Access points:"
echo "  - Homepage: http://localhost:8000"
echo "  - Chat: http://localhost:8000/chat"
echo "  - API Docs: http://localhost:8000/docs"
echo "  - Qdrant UI: http://localhost:6334"
echo ""
echo "Useful commands:"
echo "  - View logs: docker-compose logs -f"
echo "  - Restart: docker-compose restart"
echo "  - Stop: docker-compose down"
echo ""
