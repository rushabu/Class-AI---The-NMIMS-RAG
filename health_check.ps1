Set-Location -LiteralPath $PSScriptRoot
& ./venv/Scripts/python.exe scripts/health_check.py @args
exit $LASTEXITCODE
