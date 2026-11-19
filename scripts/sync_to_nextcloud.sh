#!/usr/bin/env bash
set -eo pipefail

# ==============================================================================
# ☁️ Nextcloud Remote-Kit Synchronisation (für Laptop & Smartphone unterwegs)
# ==============================================================================
# Erstellt ein komplettes Remote-Starter-Paket (Kompakt-Spickzettel, Use-Cases,
# Laptop-SSH-Launcher und Laptop-opencode.json für die Remote-W7800-GPU)
# und synchronisiert es direkt in deinen Nextcloud-Ordner:
#   /home/clemi/Nextcloud/LLM-Remote-Kit/
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
LOCAL_KIT_DIR="${BASE_DIR}/configs/laptop-remote-kit"
NEXTCLOUD_TARGET="${1:-${HOME}/Nextcloud/LLM-Remote-Kit}"
TS_IP="$(tailscale ip -4 2>/dev/null || echo '100.x.y.z')"

mkdir -p "${LOCAL_KIT_DIR}"

# 1. Laptop-SSH-Schnellstart-Skript generieren
cat << 'EOF' > "${LOCAL_KIT_DIR}/laptop-connect-ssh.sh"
#!/usr/bin/env bash
set -eo pipefail
# ==============================================================================
# 💻 Laptop 1-Klick-Verbindung zum Multi-Agent-Cockpit auf clemi-pc (via Tailscale)
# ==============================================================================
CLEMI_HOST="${CLEMI_TAILSCALE_IP:-clemi-pc}"
echo "🔗 Verbinde über Tailscale mit Multi-Agent-Studio auf ${CLEMI_HOST}..."
exec ssh -t "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/remote_agent.sh tmux"
EOF
chmod +x "${LOCAL_KIT_DIR}/laptop-connect-ssh.sh"

# 2. Laptop opencode.json (Lokale Dateien auf Laptop bearbeiten, W7800 auf clemi-pc als GPU nutzen)
cat << 'EOF' > "${LOCAL_KIT_DIR}/laptop-opencode.json"
{
  "$schema": "https://opencode.ai/config.json",
  "model": "ollama/qwen3-coder-quality",
  "small_model": "ollama/qwen3-coder-quality",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Remote W7800 48GB via Tailscale (Port 11434)",
      "options": {
        "baseURL": "http://100.x.y.z:11434/v1"
      },
      "models": {
        "qwen3-coder-quality": {
          "name": "Qwen 3 Coder Quality 30B MoE (Q8_0 - 62.7 t/s, 64k Ctx)",
          "limit": { "context": 65536, "output": 16384 }
        },
        "qwen3-coder-speed": {
          "name": "Qwen 3 Coder Speed 30B MoE (Q4_K_M - 80.6 t/s, 128k Ultra-Ctx)",
          "limit": { "context": 131072, "output": 16384 }
        },
        "qwen3.8-35b-distill": {
          "name": "Qwen 3.8 Distill 35B (Q6_K - 66.6 t/s, 96k Ctx)",
          "limit": { "context": 98304, "output": 16384 }
        }
      }
    }
  }
}
EOF

echo "✅ Lokales Remote-Kit vorbereitet in: ${LOCAL_KIT_DIR}"

# 3. Falls Nextcloud-Ordner beschreibbar ist, alle wichtigen Handbücher + Kit dorthin kopieren
if mkdir -p "${NEXTCLOUD_TARGET}" 2>/dev/null; then
    cp -f "${BASE_DIR}/docs/13_KOMPAKT_SPICKZETTEL_USE_CASES_UND_LAPTOP_REMOTE.md" "${NEXTCLOUD_TARGET}/00_KOMPAKT_SPICKZETTEL_UND_USE_CASES.md"
    cp -f "${BASE_DIR}/docs/11_SYSTEM_LANDKARTE_UND_TOOL_MATRIX.md" "${NEXTCLOUD_TARGET}/01_SYSTEM_LANDKARTE_UND_TOOL_MATRIX.md"
    cp -f "${BASE_DIR}/docs/12_GESAMTDOKU_SETUP_VON_SCRATCH.md" "${NEXTCLOUD_TARGET}/02_GESAMTDOKU_SETUP_VON_SCRATCH.md"
    cp -f "${BASE_DIR}/docs/09_TAEGLICHER_PRAXIS_GUIDE_UND_TOOL_KOMBINATIONEN.md" "${NEXTCLOUD_TARGET}/03_TAEGLICHER_PRAXIS_GUIDE.md"
    cp -f "${BASE_DIR}/docs/10_LOKALES_GEDAECHTNIS_UND_DEFAULT_CONFIG.md" "${NEXTCLOUD_TARGET}/04_LOKALES_GEDAECHTNIS_UND_DEFAULT_CONFIG.md"
    cp -f "${BASE_DIR}/docs/06_PRAXIS_LEITFADEN_GROSSE_PROJEKTE_UND_BEDIENUNG.md" "${NEXTCLOUD_TARGET}/05_LAPTOP_UND_HANDY_REMOTE_GUIDE.md"
    cp -f "${LOCAL_KIT_DIR}/laptop-connect-ssh.sh" "${NEXTCLOUD_TARGET}/laptop-connect-ssh.sh"
    sed "s/100\.x\.y\.z/${TS_IP}/g" "${LOCAL_KIT_DIR}/laptop-opencode.json" > "${NEXTCLOUD_TARGET}/laptop-opencode.json"
    echo "☁️ Nextcloud-Synchronisation erfolgreich abgeschlossen!"
    echo "📂 Alle Dokus & Laptop-Startskripte liegen jetzt in: ${NEXTCLOUD_TARGET}"
    ls -la "${NEXTCLOUD_TARGET}"
else
    echo "ℹ️ Hinweis: Konnte aus der Sandbox noch nicht direkt nach ${NEXTCLOUD_TARGET} schreiben."
    echo "   Führe im Terminal einmalig aus: /home/clemi/Projekte/LLM/scripts/sync_to_nextcloud.sh"
fi
