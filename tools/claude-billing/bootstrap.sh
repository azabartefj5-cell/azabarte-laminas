#!/usr/bin/env bash
# Instalador: deja Claude Code listo para facturar contra los creditos de API.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo
echo "== 1/4  Comprobando Node =="
command -v node >/dev/null || { echo "No hay Node. Instala Node 18+ desde https://nodejs.org"; exit 1; }
node --version
major="$(node --version | sed 's/^v//' | cut -d. -f1)"
[ "$major" -ge 18 ] || { echo "Node demasiado antiguo (hace falta 18+)."; exit 1; }

echo
echo "== 2/4  Instalando Claude Code =="
npm install -g @anthropic-ai/claude-code

echo
echo "== 3/4  Guardando la API key =="
key_file="$HOME/.config/anthropic/claude-code.key"
if [ -s "$key_file" ]; then
  read -r -p "Ya hay una key guardada. Sobrescribir? (s/N) " resp
  [[ "$resp" =~ ^[sS]$ ]] || { echo "La dejo como esta."; key_file=""; }
fi
if [ -n "$key_file" ]; then
  echo "Crea una key en https://platform.claude.com/settings/keys"
  echo "Pegala abajo: no se mostrara en pantalla ni quedara en el historial."
  read -r -s -p "API key: " plain; echo
  case "$plain" in sk-ant-*) ;; *) echo "Eso no parece una API key."; exit 1 ;; esac
  mkdir -p "$(dirname "$key_file")"
  printf '%s' "$plain" > "$key_file"
  chmod 600 "$key_file"
  unset plain
  echo "Guardada en $key_file"
fi

echo
echo "== 4/4  Comprobando saldo =="
"$here/check-credits.sh" || true

echo
echo "Listo. Para trabajar con cargo a los creditos de API:"
echo "    cd <tu proyecto> && $here/claude-api"
echo "Para volver a la suscripcion:"
echo "    $here/claude-sub"
