# Lanza Claude Code facturando contra la SUSCRIPCION (Pro/Max).
$env:ANTHROPIC_API_KEY = $null
$env:ANTHROPIC_AUTH_TOKEN = $null

if (-not $env:CLAUDE_CONFIG_DIR_SUB) { $env:CLAUDE_CONFIG_DIR_SUB = Join-Path $HOME ".claude-sub" }
$env:CLAUDE_CONFIG_DIR = $env:CLAUDE_CONFIG_DIR_SUB
New-Item -ItemType Directory -Force -Path $env:CLAUDE_CONFIG_DIR | Out-Null

Write-Host "[claude-sub] modo SUSCRIPCION  ·  config: $env:CLAUDE_CONFIG_DIR" -ForegroundColor Cyan
Write-Host "[claude-sub] si pide login, elige la cuenta de claude.ai" -ForegroundColor Cyan
& claude @args
