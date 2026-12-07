#!/usr/bin/env bash
set -eo pipefail

# ==============================================================================
# 📱💻 Remote-Zugriff für Laptop & Smartphone (via Tailscale 100.x.y.z)
# ==============================================================================
# Modi:
#   ./scripts/remote_agent.sh opencode -> Startet/verbindet Tmux-Session mit OpenCode
#   ./scripts/remote_agent.sh aider    -> Startet/verbindet Tmux-Session mit Aider (qwen3-coder-speed)
#   ./scripts/remote_agent.sh web      -> Startet OpenCode Web-UI auf Tailscale-IP :4096
# ==============================================================================

export PATH="${HOME}/.local/bin:${HOME}/.opencode/bin:${PATH}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
LLM_ROOT="$(cd "${BASE_DIR}/.." && pwd)"
TAILSCALE_IP="${TAILSCALE_HOST_IP:-$(tailscale ip -4 2>/dev/null || echo '127.0.0.1')}"
WEB_PORT="4096"

start_opencode_remote() {
    echo "🔗 Verbinde mit persistenter Remote-Tmux-Session 'opencode-remote'..."
    "${SCRIPT_DIR}/free_agent_vram.sh" --only-speedup >/dev/null 2>&1 || true
    cd "${LLM_ROOT}"
    tmux new-session -A -s "opencode-remote" "opencode"
}

start_aider_remote() {
    echo "🔗 Verbinde mit persistenter Remote-Tmux-Session 'aider-remote' (qwen3-coder-speed)..."
    "${SCRIPT_DIR}/free_agent_vram.sh" --only-speedup >/dev/null 2>&1 || true
    cd "${LLM_ROOT}"
    tmux new-session -A -s "aider-remote" "${SCRIPT_DIR}/start_aider.sh"
}

start_web_remote() {
    echo "======================================================================"
    echo "🌐 Starte OpenCode Mobile/Remote Web-UI (Tailscale-Only)"
    echo "======================================================================"
    echo "📱 Öffne auf deinem Handy oder Laptop (mit aktivem Tailscale):"
    echo "   👉 http://${TAILSCALE_IP}:${WEB_PORT}"
    echo "======================================================================"
    "${SCRIPT_DIR}/free_agent_vram.sh" --only-speedup >/dev/null 2>&1 || true
    cd "${LLM_ROOT}"
    opencode web --hostname "${TAILSCALE_IP}" --port "${WEB_PORT}"
}

MODE="${1:-menu}"

case "$MODE" in
    opencode|tmux)
        start_opencode_remote
        ;;
    aider)
        start_aider_remote
        ;;
    web)
        start_web_remote
        ;;
    *)
        echo "======================================================================"
        echo "📱💻 Remote-Agent Launcher (Laptop & Smartphone über Tailscale)"
        echo "======================================================================"
        echo "1) OpenCode Persistent CLI (General-Agent, MCP, Multi-Agent)"
        echo "2) Aider Persistent CLI    (Code-Chirurg mit qwen3-coder-speed & Git)"
        echo "3) OpenCode Web-UI         (Handy-Browser: http://${TAILSCALE_IP}:${WEB_PORT})"
        echo "4) Abbrechen"
        read -rp "Auswahl [1-4]: " rchoice
        case "$rchoice" in
            1) start_opencode_remote ;;
            2) start_aider_remote ;;
            3) start_web_remote ;;
            *) exit 0 ;;
        esac
        ;;
esac
