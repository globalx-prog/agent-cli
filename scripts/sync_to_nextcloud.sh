#!/usr/bin/env bash
set -eo pipefail

# ==============================================================================
# ☁️ Nextcloud Remote-Kit Synchronisation (Laptop-Projekte + W7800 Remote-GPU)
# ==============================================================================
# Erstellt ein vollwertiges Laptop-Paket in:
#   1) agent-cli/configs/laptop-remote-kit/
#   2) ~/Nextcloud/LLM-Remote-Kit/ (sobald im Terminal ausgeführt)
#
# Enthält:
#   • install-on-laptop.sh     -> Richtet OpenCode, Subagenten & MCP auf dem Laptop ein
#   • laptop-local-opencode.sh -> Lokale Laptop-Projekte mit der W7800 (Modi 1-5 + Tunnel) bearbeiten!
#   • laptop-connect-ssh.sh    -> Direkt auf clemi-pc Projekten im Tmux-Cockpit arbeiten
#   • laptop-opencode.json     -> Komplette Config (Ollama + Port 5002 72B + SearXNG + Memory)
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
LOCAL_KIT_DIR="${BASE_DIR}/configs/laptop-remote-kit"
NEXTCLOUD_TARGET="${1:-${HOME}/Nextcloud/LLM-Remote-Kit}"
TS_IP="$(tailscale ip -4 2>/dev/null || echo '100.x.y.z')"

mkdir -p "${LOCAL_KIT_DIR}/agents" "${LOCAL_KIT_DIR}/mcp"

# 1. Subagenten & MCP-Brücken ins Kit kopieren (für lokale Ausführung auf dem Laptop)
cp -f "${BASE_DIR}"/configs/agents/*.md "${LOCAL_KIT_DIR}/agents/"
cp -f "${BASE_DIR}/scripts/mcp_searxng_bridge.py" "${LOCAL_KIT_DIR}/mcp/"
cp -f "${BASE_DIR}/scripts/mcp_memory_bridge.py" "${LOCAL_KIT_DIR}/mcp/"

# 2. Vollwertige laptop-opencode.json generieren (nutzt SSH-Tunnel 127.0.0.1:11434 / 5002 / 8081 zu clemi-pc)
python3 -c "
import json
src = '${BASE_DIR}/configs/opencode.json'
dst = '${LOCAL_KIT_DIR}/laptop-opencode.json'
with open(src, 'r', encoding='utf-8') as f:
    cfg = json.load(f)

cfg['instructions'] = ['~/.config/opencode/MEMORY.md']
cfg['mcp']['local-searxng']['command'] = ['python3', '~/.config/opencode/mcp/mcp_searxng_bridge.py']
cfg['mcp']['local-memory']['command'] = ['python3', '~/.config/opencode/mcp/mcp_memory_bridge.py']
cfg['mcp']['playwright']['command'] = ['npx', '-y', '@playwright/mcp@latest', '--headless']
if 'obsidian-twin' in cfg.get('mcp', {}):
    del cfg['mcp']['obsidian-twin']

with open(dst, 'w', encoding='utf-8') as f:
    json.dump(cfg, f, indent=2, ensure_ascii=False)
    f.write('\n')
"

# 3. Einmaliges Laptop-Installationsskript (install-on-laptop.sh)
cat << 'EOF' > "${LOCAL_KIT_DIR}/install-on-laptop.sh"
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
EOF
chmod +x "${LOCAL_KIT_DIR}/install-on-laptop.sh"

# 4. Launcher für LOKALE Laptop-Projekte mit Remote-W7800-GPU (laptop-local-opencode.sh)
cat << 'EOF' > "${LOCAL_KIT_DIR}/laptop-local-opencode.sh"
#!/usr/bin/env bash
set -eo pipefail
# ==============================================================================
# 🚀 Lokale Projekte auf dem Laptop bearbeiten + AMD W7800 (48 GB) von clemi-pc nutzen
# ==============================================================================
export PATH="${HOME}/.opencode/bin:${HOME}/.local/bin:${PATH}"
CLEMI_HOST="${CLEMI_TAILSCALE_IP:-__TAILSCALE_IP__}"
OC_CFG="${HOME}/.config/opencode/opencode.json"
WORK_DIR="$(pwd)"

if [ "$CLEMI_HOST" = "100.x.y.z" ]; then
    read -rp "Bitte Tailscale-IP oder Hostname von clemi-pc eingeben (z.B. clemi-pc): " CLEMI_HOST
fi

# 1. Automatischer SSH-Tunnel im Hintergrund für Port 11434 (Ollama), 5002 (72B Speculative) & 8081 (SearXNG)
if ! curl -sf --noproxy '*' -m 1 http://127.0.0.1:11434/api/version >/dev/null 2>&1; then
    echo "🔗 Öffne verschlüsselten Tailscale-SSH-Tunnel zur W7800 auf ${CLEMI_HOST} (Ports 11434, 5002, 8081)..."
    ssh -fN -o ExitOnForwardFailure=no \
        -L 11434:127.0.0.1:11434 \
        -L 5002:127.0.0.1:5002 \
        -L 8081:127.0.0.1:8081 \
        "clemi@${CLEMI_HOST}"
    sleep 1
fi

set_laptop_model() {
    local m="$1"
    python3 -c "
import json
p = '${OC_CFG}'
with open(p, 'r') as f: cfg = json.load(f)
cfg['model'] = '${m}'
cfg['small_model'] = '${m}'
with open(p, 'w') as f: json.dump(cfg, f, indent=2, ensure_ascii=False); f.write('\n')
"
}

echo "======================================================================"
echo "💻🔥 LAPTOP LOKAL-PROJEKT + REMOTE AMD W7800 (48 GB VRAM)"
echo "📂 Aktuelles Laptop-Projekt: ${WORK_DIR}"
echo "======================================================================"
echo "  1) 👑 Qwen4 Allround 131k   -> strata/qwen4-35b-a3b (Strata :8080 | Balanced | Multimodal)"
echo "  2) 🔁 Inkling Repo-Fix 131k -> strata/inkling-2-mini (Strata :8080 | SQv2-20 | Vision)"
echo "  3) 🚀 Parallel Speed        -> ollama/qwen3-coder-speed (Q4_K | 74,6 t/s | 20,8 GB @32k)"
echo "  4) 🧨 Strata Basis Flash 125B-> strata/qwen3.8-flash-next (IQ4_XS | 54,0 t/s | nur mit Tunnel)"
echo "  5) 🔓 70B Speculative 32k   -> llama-speedup/llama3.3-70b-abliterated-speculative (16,7 t/s | Port 5002)"
read -rp "Modus wählen [1-5, Enter=1]: " mchoice

case "${mchoice:-1}" in
    1)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-strata" >/dev/null 2>&1 || true
        set_laptop_model "strata/qwen4-35b-a3b"
        ;;
    2)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-strata" >/dev/null 2>&1 || true
        set_laptop_model "strata/inkling-2-mini"
        ;;
    3)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-ollama" >/dev/null 2>&1 || true
        set_laptop_model "ollama/qwen3-coder-speed"
        ;;
    4)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-strata" >/dev/null 2>&1 || true
        set_laptop_model "strata/qwen3.8-flash-next"
        ;;
    5)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-speedup" >/dev/null 2>&1 || true
        set_laptop_model "llama-speedup/llama3.3-70b-abliterated-speculative"
        ;;
esac

cd "${WORK_DIR}"
exec opencode
EOF
chmod +x "${LOCAL_KIT_DIR}/laptop-local-opencode.sh"

# 5. Laptop-SSH-Schnellstart-Skript für Projekte AUF clemi-pc
cat << 'EOF' > "${LOCAL_KIT_DIR}/laptop-connect-ssh.sh"
#!/usr/bin/env bash
set -eo pipefail
CLEMI_HOST="${CLEMI_TAILSCALE_IP:-__TAILSCALE_IP__}"
echo "🔗 Verbinde über Tailscale mit Multi-Agent-Studio auf ${CLEMI_HOST}..."
exec ssh -t "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/remote_agent.sh tmux"
EOF
chmod +x "${LOCAL_KIT_DIR}/laptop-connect-ssh.sh"

echo "✅ Lokales Laptop-Remote-Kit aktualisiert in: ${LOCAL_KIT_DIR}"

# 6. Falls Nextcloud-Ordner beschreibbar ist, alles inkl. echter Tailscale-IP nach Nextcloud synchronisieren
if mkdir -p "${NEXTCLOUD_TARGET}/agents" "${NEXTCLOUD_TARGET}/mcp" 2>/dev/null; then
    cp -f "${BASE_DIR}/docs/13_KOMPAKT_SPICKZETTEL_USE_CASES_UND_LAPTOP_REMOTE.md" "${NEXTCLOUD_TARGET}/00_KOMPAKT_SPICKZETTEL_UND_USE_CASES.md"
    cp -f "${BASE_DIR}/docs/11_SYSTEM_LANDKARTE_UND_TOOL_MATRIX.md" "${NEXTCLOUD_TARGET}/01_SYSTEM_LANDKARTE_UND_TOOL_MATRIX.md"
    cp -f "${BASE_DIR}/docs/12_GESAMTDOKU_SETUP_VON_SCRATCH.md" "${NEXTCLOUD_TARGET}/02_GESAMTDOKU_SETUP_VON_SCRATCH.md"
    cp -f "${BASE_DIR}/docs/09_TAEGLICHER_PRAXIS_GUIDE_UND_TOOL_KOMBINATIONEN.md" "${NEXTCLOUD_TARGET}/03_TAEGLICHER_PRAXIS_GUIDE.md"
    cp -f "${BASE_DIR}/docs/10_LOKALES_GEDAECHTNIS_UND_DEFAULT_CONFIG.md" "${NEXTCLOUD_TARGET}/04_LOKALES_GEDAECHTNIS_UND_DEFAULT_CONFIG.md"
    cp -f "${BASE_DIR}/docs/06_PRAXIS_LEITFADEN_GROSSE_PROJEKTE_UND_BEDIENUNG.md" "${NEXTCLOUD_TARGET}/05_LAPTOP_UND_HANDY_REMOTE_GUIDE.md"

    cp -f "${LOCAL_KIT_DIR}"/agents/*.md "${NEXTCLOUD_TARGET}/agents/"
    cp -f "${LOCAL_KIT_DIR}"/mcp/*.py "${NEXTCLOUD_TARGET}/mcp/"
    cp -f "${LOCAL_KIT_DIR}/install-on-laptop.sh" "${NEXTCLOUD_TARGET}/install-on-laptop.sh"
    cp -f "${LOCAL_KIT_DIR}/laptop-opencode.json" "${NEXTCLOUD_TARGET}/laptop-opencode.json"
    sed "s/__TAILSCALE_IP__/${TS_IP}/g" "${LOCAL_KIT_DIR}/laptop-local-opencode.sh" > "${NEXTCLOUD_TARGET}/laptop-local-opencode.sh"
    sed "s/__TAILSCALE_IP__/${TS_IP}/g" "${LOCAL_KIT_DIR}/laptop-connect-ssh.sh" > "${NEXTCLOUD_TARGET}/laptop-connect-ssh.sh"
    chmod +x "${NEXTCLOUD_TARGET}"/*.sh "${NEXTCLOUD_TARGET}"/mcp/*.py

    echo "☁️ Nextcloud-Synchronisation erfolgreich abgeschlossen!"
    echo "📂 Alle Dateien liegen bereit in: ${NEXTCLOUD_TARGET}"
else
    echo "ℹ️ Führe im Terminal auf clemi-pc einmalig aus:"
    echo "   /home/clemi/Projekte/LLM/scripts/sync_to_nextcloud.sh"
fi
