#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF_FILE="$SCRIPT_DIR/theme.conf"
MODE="dark"
SOURCE_INDEX="0"
OVERRIDE_IMAGE=""
OVERRIDE_THEME=""
SET_WALLPAPER=false
DRY_RUN=false

usage() {
    cat <<'EOF'
Uso: ./sync-matugen.sh [opções]

Gera e aplica cores hexadecimais no theme.conf usando o Matugen a partir da
imagem configurada para o tema ativo (aurelia ou viridia).

Opções:
  --file <caminho>            Caminho do theme.conf (padrão: ./theme.conf)
  --theme <aurelia|viridia>   Tema alvo a atualizar (padrão: tema definido em theme=)
  --image <caminho>           Usa esta imagem em vez da definida no theme.conf
  --set-wallpaper             Também grava --image como papel de parede do tema alvo
  --mode <dark|light>         Esquema do Matugen: dark (padrão) ou light
  --source-color-index <n>    Índice da cor fonte do Matugen (padrão: 0)
  --dry-run                   Mostra as cores geradas sem alterar o theme.conf
  -h, --help                  Mostra esta ajuda

Exemplos:
  ./sync-matugen.sh
  ./sync-matugen.sh --theme viridia
  ./sync-matugen.sh --image ./minha-imagem.png --set-wallpaper
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --file)
            CONF_FILE="$2"
            shift 2
            ;;
        --theme)
            OVERRIDE_THEME="${2,,}"
            shift 2
            ;;
        --image)
            OVERRIDE_IMAGE="$2"
            shift 2
            ;;
        --set-wallpaper)
            SET_WALLPAPER=true
            shift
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

if ! command -v matugen >/dev/null 2>&1; then
    echo "Erro: 'matugen' não está instalado na máquina." >&2
    echo "Instale o matugen para extrair automaticamente a paleta da imagem." >&2
    exit 1
fi

if [[ ! -f "$CONF_FILE" ]]; then
    echo "Erro: arquivo de configuração não encontrado: $CONF_FILE" >&2
    exit 1
fi

CONF_DIR="$(cd "$(dirname "$CONF_FILE")" && pwd)"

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

ACTIVE_THEME="${OVERRIDE_THEME:-$(read_conf_key "theme")}"
ACTIVE_THEME="${ACTIVE_THEME,,}"
[[ -z "$ACTIVE_THEME" ]] && ACTIVE_THEME="aurelia"

IMAGE_PATH=""
if [[ -n "$OVERRIDE_IMAGE" ]]; then
    IMAGE_PATH="$(resolve_path "$OVERRIDE_IMAGE")"
else
    GLOBAL_BG="$(read_conf_key "backgroundImage")"
    THEMED_BG="$(read_conf_key "${ACTIVE_THEME}BackgroundImage")"
    if [[ -n "$GLOBAL_BG" ]]; then
        IMAGE_PATH="$(resolve_path "$GLOBAL_BG")"
    elif [[ -n "$THEMED_BG" ]]; then
        IMAGE_PATH="$(resolve_path "$THEMED_BG")"
    else
        DEFAULT_BG="$(read_conf_key "defaultBackground")"
        [[ -z "$DEFAULT_BG" ]] && DEFAULT_BG="assets/default-bg.png"
        IMAGE_PATH="$(resolve_path "$DEFAULT_BG")"
    fi
fi

if [[ -z "$IMAGE_PATH" || ! -f "$IMAGE_PATH" ]]; then
    echo "Erro: imagem não encontrada: '${IMAGE_PATH:-<vazio>}'" >&2
    exit 1
fi

echo "Tema alvo: $ACTIVE_THEME"
echo "Executando: matugen image \"$IMAGE_PATH\" --dry-run --json hex --source-color-index $SOURCE_INDEX"
MATUGEN_JSON="$(matugen image "$IMAGE_PATH" --dry-run --json hex --source-color-index "$SOURCE_INDEX")"

python3 - "$MATUGEN_JSON" "$CONF_FILE" "$MODE" "$DRY_RUN" "$SET_WALLPAPER" "$IMAGE_PATH" "$ACTIVE_THEME" <<'PYEOF'
import json
import re
import sys

raw_json, conf_file, mode, dry_run_str, set_wall_str, image_path, theme_prefix = sys.argv[1:8]
dry_run = dry_run_str.lower() == "true"
set_wallpaper = set_wall_str.lower() == "true"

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

def hex_to_rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))

def mix_hex(h1, h2, t):
    r1, g1, b1 = hex_to_rgb(h1)
    r2, g2, b2 = hex_to_rgb(h2)
    r = round(r1 + (r2 - r1) * t)
    g = round(g1 + (g2 - g1) * t)
    b = round(b1 + (b2 - b1) * t)
    return f"#{r:02x}{g:02x}{b:02x}"

base_tokens = {
    "BgColor": pick("background"),
    "SurfaceColor": pick("surface_container"),
    "SurfaceAltColor": pick("surface_container_high"),
    "TextColor": pick("on_surface"),
    "SubtextColor": pick("on_surface_variant"),
    "BorderColor": pick("outline_variant"),
    "AccentColor": pick("primary"),
    "AccentSecondaryColor": pick("tertiary"),
    "AccentTextColor": pick("on_primary"),
    "ErrorColor": pick("error"),
    "WarningColor": pick("secondary"),
    "SuccessColor": pick("tertiary"),
    "NotePaperColor": mix_hex("#f5ecd9", pick("primary_container", "light"), 0.22),
    "NotePaperLineColor": mix_hex("#d9ccb3", pick("outline_variant", "light"), 0.35),
    "NoteInkColor": pick("on_surface", "light"),
    "NoteAccentInkColor": pick("primary", "light"),
}

updates = {f"{theme_prefix}{suffix}": val for suffix, val in base_tokens.items()}

if set_wallpaper:
    updates[f"{theme_prefix}BackgroundImage"] = image_path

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

print(f"\nCores do tema '{theme_prefix}' sincronizadas com sucesso em: {conf_file}")
PYEOF
