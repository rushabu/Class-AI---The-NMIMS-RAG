$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot
$env:PYTHONIOENCODING = "utf-8"
$env:PYTHONUNBUFFERED = "1"
& ./venv/Scripts/python.exe -m uvicorn src.api.main:app --app-dir faculty_part --host 127.0.0.1 --port 8000
exit $LASTEXITCODE
