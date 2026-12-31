# Elegir de dónde consume Claude Code

Dos lanzadores para decidir, en cada sesión, si Claude Code factura contra la
**suscripción** (Pro/Max) o contra los **créditos de la Console** (API).

Cada uno usa su propio `CLAUDE_CONFIG_DIR`, así que las credenciales no se
pisan y puedes alternar sin volver a hacer login.

> Estos scripts sólo sirven para Claude Code **local** (CLI).
> Claude Code en la web (claude.ai/code) siempre va contra la suscripción.

## Instalación en un comando

```powershell
.\tools\claude-billing\bootstrap.ps1
```

```bash
./tools/claude-billing/bootstrap.sh
```

Comprueba Node, instala Claude Code, te pide la API key (oculta, no queda en el
historial del shell) y comprueba el saldo. **Nunca pegues la key en un chat ni
la guardes en el repo**: si se expone, anúlala en la Console y crea otra.

## Instalación manual

```bash
npm install -g @anthropic-ai/claude-code
```

Guarda la API key (creada en https://platform.claude.com/settings/keys) fuera
del repo:

```bash
mkdir -p ~/.config/anthropic
printf '%s' 'sk-ant-...' > ~/.config/anthropic/claude-code.key
chmod 600 ~/.config/anthropic/claude-code.key
```

### Windows (PowerShell)

Usa los `.ps1`: `claude-sub.ps1`, `claude-api.ps1`, `check-credits.ps1`.
Si PowerShell se niega a ejecutarlos:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

La key va en `%USERPROFILE%\.config\anthropic\claude-code.key`:

```powershell
New-Item -ItemType Directory -Force -Path "$HOME\.config\anthropic"
Set-Content -NoNewline -Path "$HOME\.config\anthropic\claude-code.key" -Value 'sk-ant-...'
```

### macOS / Linux / WSL / Git Bash

Pon los lanzadores en el PATH:

```bash
ln -s "$PWD/tools/claude-billing/claude-sub" ~/.local/bin/claude-sub
ln -s "$PWD/tools/claude-billing/claude-api" ~/.local/bin/claude-api
```

## Uso

```bash
claude-sub
```

```bash
claude-api
```

Dentro de la sesión, `/status` dice contra qué cuenta está autenticado y
`/cost` el gasto acumulado. En modo API, el gasto aparece además en
Console → Gasto y uso → **Uso de Claude Code**.

## Comprobar si los créditos cubren el gasto

```bash
./tools/claude-billing/check-credits.sh
```

Hace una llamada mínima (unos 15 tokens de Haiku) e interpreta la respuesta:
`200` = la key funciona y hay saldo; `400 credit balance` = no hay saldo
aplicable.

**Ojo con los créditos promocionales.** En Facturación, la columna *Se aplica a*
de cada crédito promocional dice exactamente qué productos cubre. Si Claude Code
no está en esa lista, el modo `claude-api` no se descontará de ahí aunque la key
sea válida — y sin método de pago ni saldo comprado la llamada fallará en seco
en lugar de cobrarte. Los créditos promocionales también **caducan** en la fecha
indicada y no se reembolsan.

## Variables

| Variable | Qué hace |
|---|---|
| `ANTHROPIC_KEY_FILE` | Ruta alternativa al fichero con la key |
| `CLAUDE_CONFIG_DIR_SUB` | Config de la sesión de suscripción (por defecto `~/.claude-sub`) |
| `CLAUDE_CONFIG_DIR_API` | Config de la sesión de API (por defecto `~/.claude-api`) |
