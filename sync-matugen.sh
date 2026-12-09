#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF_FILE="$SCRIPT_DIR/theme.conf"
MODE="dark"
SOURCE_INDEX="0"
OVERRIDE_IMAGE=""
DRY_RUN=false
CLEAR_COLORS=false

usage() {
    cat <<'EOF'
Uso: ./sync-matugen.sh [opções]

Gera e aplica cores hexadecimais gerais no theme.conf usando o Matugen a
partir da imagem permanente do tema ativo (aurelia ou viridia), ou de uma
imagem informada com --image.

Opções:
  --file <caminho>            Caminho do theme.conf (padrão: ./theme.conf)
  --image <caminho>           Usa esta imagem para gerar as cores
  --mode <dark|light>         Esquema do Matugen: dark (padrão) ou light
  --source-color-index <n>    Índice da cor fonte do Matugen (padrão: 0)
  --clear                     Limpa as cores gerais no theme.conf (volta à paleta nativa do tema)
  --dry-run                   Mostra as cores geradas sem alterar o theme.conf
  -h, --help                  Mostra esta ajuda

Exemplos:
  ./sync-matugen.sh
  ./sync-matugen.sh --image ./wallhaven-jexerw_1920x1080.png
  ./sync-matugen.sh --clear
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --file)
            CONF_FILE="$2"
            shift 2
            ;;
        --image)
            OVERRIDE_IMAGE="$2"
            shift 2
            ;;
        --mode)
            if [[ "$2" != "dark" && "$2" != "light" ]]; then
                echo "Erro: --mode deve ser 'dark' ou 'light'." >&2
                exit 1
            fi
            MODE="$2"
            shift 2
            ;;
        --source-color-index)
            if [[ ! "$2" =~ ^[0-9]+$ ]]; then
                echo "Erro: --source-color-index deve ser um número inteiro." >&2
                exit 1
            fi
            SOURCE_INDEX="$2"
            shift 2
            ;;
        --clear)
            CLEAR_COLORS=true
            shift
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Opção desconhecida: $1" >&2
            usage
            exit 1
            ;;
    esac
done

if [[ ! -f "$CONF_FILE" ]]; then
    echo "Erro: arquivo de configuração não encontrado: $CONF_FILE" >&2
    exit 1
fi

CONF_DIR="$(cd "$(dirname "$CONF_FILE")" && pwd)"

if [[ "$CLEAR_COLORS" == "true" ]]; then
    python3 - "$CONF_FILE" "$DRY_RUN" <<'PYEOF'
import re
import sys

conf_file, dry_run_str = sys.argv[1:3]
dry_run = dry_run_str.lower() == "true"
keys = {
    "bgColor", "surfaceColor", "surfaceAltColor", "textColor",
    "subtextColor", "borderColor", "accentColor", "accentTextColor",
    "errorColor", "warningColor", "successColor",
}
with open(conf_file, "r", encoding="utf-8") as f:
    lines = f.readlines()

key_re = re.compile(r"^([A-Za-z0-9_]+)=(.*)$")
out = []
for line in lines:
    m = key_re.match(line.rstrip("\r\n"))
    if m and m.group(1) in keys:
        out.append(f"{m.group(1)}=\n")
    else:
        out.append(line)

if not dry_run:
    with open(conf_file, "w", encoding="utf-8") as f:
        f.writelines(out)
    print(f"Cores gerais limpas em {conf_file} (cada tema usará sua paleta nativa).")
else:
    print("(--dry-run ativo: cores seriam limpas para usar a paleta nativa)")
PYEOF
    exit 0
fi

if ! command -v matugen >/dev/null 2>&1; then
    echo "Erro: 'matugen' não está instalado na máquina." >&2
    echo "Instale o matugen para extrair automaticamente a paleta da imagem." >&2
    exit 1
fi

read_conf_key() {
    local key="$1"
    local line
    line="$(grep -E "^${key}=" "$CONF_FILE" | tail -n 1 || true)"
    echo "${line#*=}"
}

resolve_path() {
    local p="$1"
    p="${p#file://}"
    if [[ -z "$p" ]]; then
        echo ""
        return
    fi
    if [[ "$p" == /* ]]; then
        echo "$p"
    else
        echo "$CONF_DIR/$p"
    fi
}

ACTIVE_THEME="$(read_conf_key "theme")"
ACTIVE_THEME="${ACTIVE_THEME,,}"
[[ -z "$ACTIVE_THEME" ]] && ACTIVE_THEME="aurelia"

IMAGE_PATH=""
if [[ -n "$OVERRIDE_IMAGE" ]]; then
    IMAGE_PATH="$(resolve_path "$OVERRIDE_IMAGE")"
elif [[ "$ACTIVE_THEME" == "viridia" ]]; then
    IMAGE_PATH="$CONF_DIR/wallhaven-jexerw_1920x1080.png"
else
    IMAGE_PATH="$CONF_DIR/wallhaven-ey5pro_1920x1080.png"
fi

if [[ -z "$IMAGE_PATH" || ! -f "$IMAGE_PATH" ]]; then
    echo "Erro: imagem não encontrada: '${IMAGE_PATH:-<vazio>}'" >&2
    exit 1
fi

echo "Tema ativo: $ACTIVE_THEME"
echo "Executando: matugen image \"$IMAGE_PATH\" --dry-run --json hex --source-color-index $SOURCE_INDEX"
MATUGEN_JSON="$(matugen image "$IMAGE_PATH" --dry-run --json hex --source-color-index "$SOURCE_INDEX")"

python3 - "$MATUGEN_JSON" "$CONF_FILE" "$MODE" "$DRY_RUN" <<'PYEOF'
import json
import re
import sys

raw_json, conf_file, mode, dry_run_str = sys.argv[1:5]
dry_run = dry_run_str.lower() == "true"

data = json.loads(raw_json)
colors = data.get("colors", {})

def pick(name, target_mode=mode, fallback="#7aa2f7"):
    entry = colors.get(name, {})
    if isinstance(entry, dict):
        if target_mode in entry and isinstance(entry[target_mode], dict):
            return entry[target_mode].get("color", fallback)
        if "default" in entry and isinstance(entry["default"], dict):
            return entry["default"].get("color", fallback)
    return fallback

updates = {
    "bgColor": pick("background"),
    "surfaceColor": pick("surface_container"),
    "surfaceAltColor": pick("surface_container_high"),
    "textColor": pick("on_surface"),
    "subtextColor": pick("on_surface_variant"),
    "borderColor": pick("outline_variant"),
    "accentColor": pick("primary"),
    "accentTextColor": pick("on_primary"),
    "errorColor": pick("error"),
    "warningColor": pick("secondary"),
    "successColor": pick("tertiary"),
}

for k, v in updates.items():
    print(f"  {k}={v}")

if dry_run:
    print("\n(--dry-run ativo: nenhuma alteração gravada no theme.conf)")
    sys.exit(0)

with open(conf_file, "r", encoding="utf-8") as f:
    lines = f.readlines()

seen = set()
new_lines = []
key_re = re.compile(r"^([A-Za-z0-9_]+)=(.*)$")

for line in lines:
    m = key_re.match(line.rstrip("\r\n"))
    if m and m.group(1) in updates:
        k = m.group(1)
        new_lines.append(f"{k}={updates[k]}\n")
        seen.add(k)
    else:
        new_lines.append(line)

for k, v in updates.items():
    if k not in seen:
        new_lines.append(f"{k}={v}\n")

with open(conf_file, "w", encoding="utf-8") as f:
    f.writelines(new_lines)

print(f"\nCores gerais sincronizadas com sucesso em: {conf_file}")
PYEOF
