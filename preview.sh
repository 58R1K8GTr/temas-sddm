#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_ARG=""

usage() {
    cat <<'EOF'
Uso: ./preview.sh [tema]
     ./preview.sh [--theme <aurelia|viridia|nocturna|aetherdock>]

Pré-visualiza o tema SDDM sem modificar o arquivo theme.conf.
Se nenhum tema for informado, usa o tema definido em theme.conf.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --theme|-t)
            if [[ $# -lt 2 ]]; then
                echo "Erro: informe o nome do tema após $1." >&2
                exit 1
            fi
            THEME_ARG="${2,,}"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            echo "Opção desconhecida: $1" >&2
            usage
            exit 1
            ;;
        *)
            THEME_ARG="${1,,}"
            shift
            ;;
    esac
done

GREETER_BIN=""
if command -v sddm-greeter-qt6 >/dev/null 2>&1; then
    GREETER_BIN="sddm-greeter-qt6"
elif command -v sddm-greeter >/dev/null 2>&1; then
    GREETER_BIN="sddm-greeter"
else
    echo "Erro: sddm-greeter-qt6 ou sddm-greeter não encontrado no PATH." >&2
    exit 1
fi

# Allow local file reads in preview for Viridia's mounted-filesystem list.

if [[ -z "$THEME_ARG" ]]; then
    THEME_ARG="$(sed -nE 's/^[[:space:]]*theme[[:space:]]*=[[:space:]]*([a-zA-Z0-9_-]+).*/\1/p' "$SCRIPT_DIR/theme.conf" | head -n 1)"
    if [[ -z "$THEME_ARG" ]]; then
        echo "Erro: não encontrei uma opção 'theme=' válida em $SCRIPT_DIR/theme.conf." >&2
        exit 1
    fi
    case "$THEME_ARG" in
        aurelia|viridia|nocturna|aetherdock) ;;
        *)
            echo "Erro: tema inválido '$THEME_ARG' em $SCRIPT_DIR/theme.conf. Use: aurelia, viridia, nocturna ou aetherdock." >&2
            exit 1
            ;;
    esac
    echo "Pré-visualizando '$THEME_ARG' direto dos arquivos atuais do projeto..."
    exec env QML_XHR_ALLOW_FILE_READ=1 "$GREETER_BIN" --test-mode --theme "$SCRIPT_DIR"
fi

case "$THEME_ARG" in
    aurelia|viridia|nocturna|aetherdock) ;;
    *)
        echo "Erro: tema inválido '$THEME_ARG'. Use: aurelia, viridia, nocturna ou aetherdock." >&2
        exit 1
        ;;
esac

TMP_DIR="$(mktemp -d /tmp/sddm-preview-XXXXXX)"
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

for item in "$SCRIPT_DIR"/*; do
    base="$(basename "$item")"
    if [[ "$base" == "theme.conf" ]]; then
        continue
    fi
    ln -s "$item" "$TMP_DIR/$base"
done

python3 - "$SCRIPT_DIR/theme.conf" "$TMP_DIR/theme.conf" "$THEME_ARG" <<'PYEOF'
import re
import sys

src, dst, theme_name = sys.argv[1:4]
with open(src, "r", encoding="utf-8") as f:
    lines = f.readlines()

replaced = False
out = []
for line in lines:
    if re.match(r"^\s*theme\s*=", line):
        out.append(f"theme={theme_name}\n")
        replaced = True
    else:
        out.append(line)

if not replaced:
    out.append(f"\ntheme={theme_name}\n")

with open(dst, "w", encoding="utf-8") as f:
    f.writelines(out)
PYEOF

echo "Pré-visualizando '$THEME_ARG' (sem alterar $SCRIPT_DIR/theme.conf)..."
QML_XHR_ALLOW_FILE_READ=1 "$GREETER_BIN" --test-mode --theme "$TMP_DIR"
