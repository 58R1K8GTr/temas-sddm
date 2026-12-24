#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF_FILE="$SCRIPT_DIR/theme.conf"
MODE="dark"
SOURCE_INDEX="0"
OVERRIDE_IMAGE=""
TARGET_THEME=""
SHOW_ALL=false
RAW_JSON=false

usage() {
    cat <<'EOF'
Uso: ./matugen-colors.sh [opções]

Inspeciona e exibe as cores hexadecimais extraídas de um wallpaper pelo Matugen
(sem modificar o theme.conf), facilitando descobrir a paleta de cada imagem.

Opções:
  --theme <aurelia|viridia|nocturna>  Inspeciona o wallpaper do tema escolhido
  --all                               Inspeciona todos os 3 temas configurados
  --image <caminho>                   Inspeciona qualquer imagem informada
  --mode <dark|light>                 Esquema do Matugen: dark (padrão) ou light
  --source-color-index <n>            Índice da cor fonte (padrão: 0)
  --json                              Exibe o JSON bruto do Matugen
  -h, --help                          Mostra esta ajuda

Exemplos:
  ./matugen-colors.sh
  ./matugen-colors.sh --theme nocturna
  ./matugen-colors.sh --all
  ./matugen-colors.sh --image ./assets/wallpapers/wallhaven-0wxo3r_1920x1080.png
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --theme)
            TARGET_THEME="${2,,}"
            shift 2
            ;;
        --all)
            SHOW_ALL=true
            shift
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
        --json)
            RAW_JSON=true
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
    exit 1
fi

theme_wallpaper() {
    case "$1" in
        aurelia)
            echo "$SCRIPT_DIR/assets/wallpapers/wallhaven-ey5pro_1920x1080.png"
            ;;
        viridia)
            echo "$SCRIPT_DIR/assets/wallpapers/wallhaven-jexerw_1920x1080.png"
            ;;
        nocturna)
            echo "$SCRIPT_DIR/assets/wallpapers/wallhaven-0wxo3r_1920x1080.png"
            ;;
        *)
            echo ""
            ;;
    esac
}

inspect_image() {
    local label="$1"
    local img="$2"

    if [[ ! -f "$img" ]]; then
        echo "Erro: imagem não encontrada: $img" >&2
        return 1
    fi

    local json_out
    json_out="$(matugen image "$img" --dry-run --json hex --source-color-index "$SOURCE_INDEX")"

    if [[ "$RAW_JSON" == "true" ]]; then
        echo "$json_out"
        return 0
    fi

    python3 - "$label" "$img" "$MODE" "$json_out" <<'PYEOF'
import json
import sys

label, img, mode, raw = sys.argv[1:5]
data = json.loads(raw)
colors = data.get("colors", {})

def pick(name, target_mode=mode, fallback="#000000"):
    entry = colors.get(name, {})
    if isinstance(entry, dict):
        if target_mode in entry and isinstance(entry[target_mode], dict):
            return entry[target_mode].get("color", fallback)
        if "default" in entry and isinstance(entry["default"], dict):
            return entry["default"].get("color", fallback)
    return fallback

def swatch(hex_str):
    h = hex_str.lstrip("#")
    if len(h) != 6:
        return "  "
    r, g, b = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
    return f"\033[48;2;{r};{g};{b}m    \033[0m"

mapping = [
    ("bgColor", "background"),
    ("surfaceColor", "surface_container"),
    ("surfaceAltColor", "surface_container_high"),
    ("textColor", "on_surface"),
    ("subtextColor", "on_surface_variant"),
    ("borderColor", "outline_variant"),
    ("accentColor", "primary"),
    ("accentTextColor", "on_primary"),
    ("errorColor", "error"),
    ("warningColor", "secondary"),
    ("successColor", "tertiary"),
]

print(f"\n=== {label} ({mode}) ===")
print(f"Imagem: {img}")
print(f"Cor fonte: {swatch(pick('source_color'))} {pick('source_color')}\n")

for conf_key, m3_key in mapping:
    hx = pick(m3_key)
    print(f"  {swatch(hx)}  {conf_key:<16} = {hx}   ({m3_key})")
PYEOF
}

if [[ -n "$OVERRIDE_IMAGE" ]]; then
    if [[ "$OVERRIDE_IMAGE" != /* ]]; then
        OVERRIDE_IMAGE="$SCRIPT_DIR/$OVERRIDE_IMAGE"
    fi
    inspect_image "Imagem personalizada" "$OVERRIDE_IMAGE"
    exit 0
fi

if [[ "$SHOW_ALL" == "true" ]]; then
    for t in aurelia viridia nocturna; do
        inspect_image "Tema: $t" "$(theme_wallpaper "$t")"
    done
    exit 0
fi

if [[ -z "$TARGET_THEME" && -f "$CONF_FILE" ]]; then
    TARGET_THEME="$(grep -E '^theme=' "$CONF_FILE" | tail -n 1 | cut -d'=' -f2- | tr '[:upper:]' '[:lower:]' || true)"
fi
[[ -z "$TARGET_THEME" ]] && TARGET_THEME="nocturna"

IMG="$(theme_wallpaper "$TARGET_THEME")"
if [[ -z "$IMG" ]]; then
    echo "Erro: tema desconhecido '$TARGET_THEME'. Use aurelia, viridia ou nocturna." >&2
    exit 1
fi

inspect_image "Tema: $TARGET_THEME" "$IMG"
