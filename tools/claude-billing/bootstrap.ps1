# Instalador: deja Claude Code listo para facturar contra los creditos de API.
# Uso:  .\bootstrap.ps1
$ErrorActionPreference = "Stop"

Write-Host "`n== 1/4  Comprobando Node ==" -ForegroundColor Cyan
try {
  $nodeVersion = (& node --version)
  Write-Host "Node $nodeVersion"
  $major = [int](($nodeVersion -replace '^v','') -split '\.')[0]
  if ($major -lt 18) { throw "Node $nodeVersion es demasiado antiguo (hace falta 18+)." }
} catch {
  Write-Host "No hay Node 18+. Instalalo desde https://nodejs.org y vuelve a lanzar esto." -ForegroundColor Red
  exit 1
}

Write-Host "`n== 2/4  Instalando Claude Code ==" -ForegroundColor Cyan
if (Get-Command claude -ErrorAction SilentlyContinue) {
  Write-Host "Ya estaba instalado; actualizando."
}
& npm install -g @anthropic-ai/claude-code
if ($LASTEXITCODE -ne 0) { Write-Host "Fallo npm install." -ForegroundColor Red; exit 1 }

Write-Host "`n== 3/4  Guardando la API key ==" -ForegroundColor Cyan
$keyFile = Join-Path $HOME ".config\anthropic\claude-code.key"
$write = $true
if (Test-Path $keyFile) {
  $resp = Read-Host "Ya hay una key guardada. Sobrescribir? (s/N)"
  if ($resp -notmatch '^[sS]') { $write = $false; Write-Host "La dejo como esta." }
}
if ($write) {
  Write-Host "Crea una key en https://platform.claude.com/settings/keys"
  Write-Host "Pegala abajo: no se mostrara en pantalla ni quedara en el historial." -ForegroundColor Yellow
  $sec = Read-Host "API key" -AsSecureString
  $plain = [System.Net.NetworkCredential]::new('', $sec).Password
  if (-not $plain.StartsWith("sk-ant-")) { Write-Host "Eso no parece una API key." -ForegroundColor Red; exit 1 }
  New-Item -ItemType Directory -Force -Path (Split-Path $keyFile) | Out-Null
  Set-Content -NoNewline -Path $keyFile -Value $plain
  # Solo el usuario actual puede leerla.
  $acl = Get-Acl $keyFile
  $acl.SetAccessRuleProtection($true, $false)
  $acl.SetAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule(
    $env:USERNAME, "FullControl", "Allow")))
  Set-Acl -Path $keyFile -AclObject $acl
  Write-Host "Guardada en $keyFile" -ForegroundColor Green
}

Write-Host "`n== 4/4  Comprobando saldo ==" -ForegroundColor Cyan
& (Join-Path $PSScriptRoot "check-credits.ps1")

Write-Host "`nListo. Para trabajar con cargo a los creditos de API:" -ForegroundColor Green
Write-Host "    cd <tu proyecto>"
Write-Host "    $(Join-Path $PSScriptRoot 'claude-api.ps1')"
Write-Host "Para volver a la suscripcion:"
Write-Host "    $(Join-Path $PSScriptRoot 'claude-sub.ps1')"
