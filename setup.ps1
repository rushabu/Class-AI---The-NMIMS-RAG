param([ValidateSet("Docker", "Local")][string]$Mode = "Docker")
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot
function Invoke-Checked {
    param([string]$Command, [string[]]$CommandArgs)
    & $Command @CommandArgs
    if ($LASTEXITCODE -ne 0) { throw "$Command failed with exit code $LASTEXITCODE" }
}
$env:PYTHONIOENCODING = "utf-8"
if (!(Test-Path -LiteralPath "venv/Scripts/python.exe")) {
    Invoke-Checked "python" @("-m", "venv", "venv")
}
$projectPython = Join-Path $PSScriptRoot "venv/Scripts/python.exe"
if ($Mode -eq "Local") {
    Invoke-Checked $projectPython @("-m", "pip", "install", "-r", "requirements-lock.txt")
} else {
    Invoke-Checked $projectPython @("-m", "pip", "install", "python-dotenv>=1,<2", "bcrypt>=4.2,<5")
}
Invoke-Checked $projectPython @("scripts/configure_demo.py")
Invoke-Checked "docker" @("compose", "up", "-d", "qdrant")
Write-Host "Ollama must be running. Required models: gemma3:12b and bge-m3."
if ($Mode -eq "Docker") {
    Invoke-Checked "docker" @("compose", "up", "-d", "--build", "faculty_api")
    Write-Host "Index documents using the commands in INSTALL.md, then open http://localhost:8000/signin"
} else {
    Write-Host "Dependencies ready. Index documents using INSTALL.md, then run .\run_local.ps1"
}
