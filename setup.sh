#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mode="${1:-docker}"
[[ "$mode" == "docker" || "$mode" == "local" ]] || { echo "Usage: $0 [docker|local]"; exit 1; }
export PYTHONIOENCODING=utf-8
[[ -x venv/bin/python ]] || python3 -m venv venv
if [[ "$mode" == "local" ]]; then
    venv/bin/python -m pip install -r requirements-lock.txt
else
    venv/bin/python -m pip install 'python-dotenv>=1,<2' 'bcrypt>=4.2,<5'
fi
venv/bin/python scripts/configure_demo.py
docker compose up -d qdrant
echo "Start Ollama with gemma3:12b and bge-m3 installed."
if [[ "$mode" == "docker" ]]; then
    docker compose up -d --build faculty_api
else
    echo "Index documents (INSTALL.md), then run: venv/bin/python -m uvicorn src.api.main:app --app-dir faculty_part --port 8000"
fi
