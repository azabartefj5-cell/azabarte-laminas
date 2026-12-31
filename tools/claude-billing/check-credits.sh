#!/usr/bin/env bash
# Comprueba si tu API key funciona y si hay saldo (promocional o comprado)
# que cubra la llamada. Gasta una cantidad ridicula: ~15 tokens de Haiku.
set -euo pipefail

KEY_FILE="${ANTHROPIC_KEY_FILE:-$HOME/.config/anthropic/claude-code.key}"
if [[ -z "${ANTHROPIC_API_KEY:-}" ]]; then
  [[ -r "$KEY_FILE" ]] || { echo "No hay key en \$ANTHROPIC_API_KEY ni en $KEY_FILE" >&2; exit 1; }
  ANTHROPIC_API_KEY="$(tr -d '[:space:]' < "$KEY_FILE")"
fi

tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT

code="$(curl -sS -o "$tmp" -w '%{http_code}' https://api.anthropic.com/v1/messages \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H 'anthropic-version: 2023-06-01' \
  -H 'content-type: application/json' \
  -d '{"model":"claude-haiku-5-5","max_tokens":5,"messages":[{"role":"user","content":"di ok"}]}')"

echo "HTTP $code"
echo "---"
cat "$tmp"; echo
echo "---"

case "$code" in
  200) echo "OK: la key funciona y la llamada se ha cobrado al saldo de la Console."
       echo "    Mira Gasto y uso -> Facturacion: si el crédito promocional ha bajado, te cubre." ;;
  400) grep -q 'credit balance' "$tmp" \
         && echo "SIN SALDO aplicable: el promocional no cubre esta llamada o se agoto/caduco." \
         || echo "Peticion rechazada: lee el mensaje de arriba." ;;
  401) echo "Key invalida o revocada." ;;
  429) echo "Rate limit: la key es valida, reintenta en un momento." ;;
  *)   echo "Respuesta inesperada." ;;
esac
