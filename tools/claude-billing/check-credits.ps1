# Comprueba si tu API key funciona y si hay saldo que cubra la llamada.
# Gasta una cantidad ridicula: ~15 tokens de Haiku.
$keyFile = if ($env:ANTHROPIC_KEY_FILE) { $env:ANTHROPIC_KEY_FILE }
           else { Join-Path $HOME ".config\anthropic\claude-code.key" }

$key = $env:ANTHROPIC_API_KEY
if (-not $key) {
  if (-not (Test-Path $keyFile)) { Write-Error "No hay key en ANTHROPIC_API_KEY ni en $keyFile"; exit 1 }
  $key = (Get-Content -Raw $keyFile).Trim()
}

$body = @{
  model      = "claude-haiku-5-5"
  max_tokens = 5
  messages   = @(@{ role = "user"; content = "di ok" })
} | ConvertTo-Json -Depth 5

try {
  $r = Invoke-WebRequest -Uri "https://api.anthropic.com/v1/messages" -Method Post `
        -Headers @{ "x-api-key" = $key; "anthropic-version" = "2023-06-01"; "content-type" = "application/json" } `
        -Body $body -SkipHttpErrorCheck
} catch {
  Write-Error $_; exit 1
}

Write-Host "HTTP $($r.StatusCode)"
Write-Host "---"
Write-Host $r.Content
Write-Host "---"

switch ($r.StatusCode) {
  200 { Write-Host "OK: la key funciona y la llamada se ha cobrado al saldo de la Console." -ForegroundColor Green
        Write-Host "    Mira Gasto y uso -> Facturacion: si el credito promocional ha bajado, te cubre." }
  400 { if ($r.Content -match "credit balance") {
          Write-Host "SIN SALDO aplicable: el promocional no cubre esta llamada o se agoto/caduco." -ForegroundColor Red
        } else { Write-Host "Peticion rechazada: lee el mensaje de arriba." -ForegroundColor Red } }
  401 { Write-Host "Key invalida o revocada." -ForegroundColor Red }
  429 { Write-Host "Rate limit: la key es valida, reintenta en un momento." -ForegroundColor Yellow }
  default { Write-Host "Respuesta inesperada." -ForegroundColor Yellow }
}
