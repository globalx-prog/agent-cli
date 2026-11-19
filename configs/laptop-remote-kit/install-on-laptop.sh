#!/usr/bin/env bash
set -eo pipefail
# ==============================================================================
# 💻 Einmaliges Setup auf deinem Laptop (aus dem Nextcloud-Ordner starten)
# ==============================================================================
KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OC_DIR="${HOME}/.config/opencode"

echo "======================================================================"
echo "💻 Richtet OpenCode auf dem Laptop für die Remote-W7800 (clemi-pc) ein"
echo "======================================================================"

if ! command -v opencode >/dev/null 2>&1 && [ ! -x "${HOME}/.opencode/bin/opencode" ]; then
    echo "▶ Installiere OpenCode CLI auf dem Laptop..."
    curl -fsSL https://opencode.ai/install | bash
fi

mkdir -p "${OC_DIR}/agent" "${OC_DIR}/mcp" "${HOME}/.local/bin"
cp -f "${KIT_DIR}"/agents/*.md "${OC_DIR}/agent/"
cp -f "${KIT_DIR}"/mcp/*.py "${OC_DIR}/mcp/"
chmod +x "${OC_DIR}"/mcp/*.py

# Ersetze '~' durch den echten HOME-Pfad des Laptops in opencode.json
sed "s|~/.config/opencode|${OC_DIR}|g" "${KIT_DIR}/laptop-opencode.json" > "${OC_DIR}/opencode.json"

# Initialisiere lokales Laptop-Gedächtnis (MEMORY.md)
python3 "${OC_DIR}/mcp/mcp_memory_bridge.py" --cli reset-defaults >/dev/null 2>&1 || true
if [ -f "${OC_DIR}/configs/MEMORY.md" ]; then
    cp -f "${OC_DIR}/configs/MEMORY.md" "${OC_DIR}/MEMORY.md"
fi

# Installiere 'opencode-laptop' Befehl global in ~/.local/bin
ln -sfn "${KIT_DIR}/laptop-local-opencode.sh" "${HOME}/.local/bin/opencode-laptop"
chmod +x "${KIT_DIR}/laptop-local-opencode.sh" "${KIT_DIR}/laptop-connect-ssh.sh"

echo "✅ Laptop-Setup abgeschlossen!"
echo "👉 Du kannst jetzt auf dem Laptop in JEDEM lokalen Projektordner tippen:"
echo "   opencode-laptop"
