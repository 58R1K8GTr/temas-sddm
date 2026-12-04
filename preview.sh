#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if command -v sddm-greeter-qt6 >/dev/null 2>&1; then
    exec sddm-greeter-qt6 --test-mode --theme "$SCRIPT_DIR"
elif command -v sddm-greeter >/dev/null 2>&1; then
    exec sddm-greeter --test-mode --theme "$SCRIPT_DIR"
else
    echo "Erro: sddm-greeter-qt6 ou sddm-greeter não encontrado no PATH." >&2
    exit 1
fi
