# Lanza Claude Code facturando contra los CREDITOS DE API de la Console.
$keyFile = if ($env:ANTHROPIC_KEY_FILE) { $env:ANTHROPIC_KEY_FILE }
           else { Join-Path $HOME ".config\anthropic\claude-code.key" }

if (-not $env:ANTHROPIC_API_KEY) {
  if (-not (Test-Path $keyFile)) {
    Write-Host "[claude-api] No encuentro la API key." -ForegroundColor Red
    Write-Host "  Crea una en https://platform.claude.com/settings/keys y guardala asi:"
    Write-Host "    New-Item -ItemType Directory -Force -Path (Split-Path '$keyFile')"
    Write-Host "    Set-Content -NoNewline -Path '$keyFile' -Value 'sk-ant-...'"
    exit 1
  }
  $env:ANTHROPIC_API_KEY = (Get-Content -Raw $keyFile).Trim()
}

if (-not $env:CLAUDE_CONFIG_DIR_API) { $env:CLAUDE_CONFIG_DIR_API = Join-Path $HOME ".claude-api" }
$env:CLAUDE_CONFIG_DIR = $env:CLAUDE_CONFIG_DIR_API
New-Item -ItemType Directory -Force -Path $env:CLAUDE_CONFIG_DIR | Out-Null

$tail = $env:ANTHROPIC_API_KEY.Substring($env:ANTHROPIC_API_KEY.Length - 6)
Write-Host "[claude-api] modo API  ·  key ...$tail  ·  config: $env:CLAUDE_CONFIG_DIR" -ForegroundColor Yellow
Write-Host "[claude-api] dentro, comprueba con /status y vigila el gasto con /cost" -ForegroundColor Yellow
& claude @args
