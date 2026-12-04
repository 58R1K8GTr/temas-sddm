#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_NAME="aurelia"
MODE="${1:---local}"

copy_theme() {
    local dest="$1"
    local use_sudo="$2"
    if [[ "$use_sudo" == "true" ]]; then
        sudo mkdir -p "$(dirname "$dest")"
        sudo rm -rf "$dest"
        sudo mkdir -p "$dest"
        # Copy theme files excluding personal wallhaven-* backups
        tar -C "$SCRIPT_DIR" --exclude='.git' --exclude='wallhaven-*' -cf - . | sudo tar -C "$dest" -xf -
    else
        mkdir -p "$(dirname "$dest")"
        rm -rf "$dest"
        mkdir -p "$dest"
        tar -C "$SCRIPT_DIR" --exclude='.git' --exclude='wallhaven-*' -cf - . | tar -C "$dest" -xf -
    fi
}

case "$MODE" in
    --local)
        TARGET_DIR="$HOME/.local/share/sddm/themes/$THEME_NAME"
        copy_theme "$TARGET_DIR" "false"
        echo "Tema instalado em: $TARGET_DIR"
        echo ""
        echo "Para ativar no SDDM, configure /etc/sddm.conf.d/10-theme.conf com:"
        echo "  [Theme]"
        echo "  Current=$TARGET_DIR"
        ;;
    --system)
        TARGET_DIR="/usr/share/sddm/themes/$THEME_NAME"
        copy_theme "$TARGET_DIR" "true"
        echo "Tema instalado em: $TARGET_DIR"
        echo ""
        echo "Para ativar no SDDM, configure /etc/sddm.conf.d/10-theme.conf com:"
        echo "  [Theme]"
        echo "  Current=$THEME_NAME"
        ;;
    -h|--help)
        echo "Uso: ./install.sh [--local | --system]"
        echo "  --local   Instala em ~/.local/share/sddm/themes/aurelia (padrão)"
        echo "  --system  Instala em /usr/share/sddm/themes/aurelia (usa sudo)"
        ;;
    *)
        echo "Opção inválida: $MODE" >&2
        echo "Use --local ou --system" >&2
        exit 1
        ;;
esac
