#!/usr/bin/env bash
set -eo pipefail

# ==============================================================================
# 📊 System- & Agenten-Status Dashboard (W7800 48 GB)
# ==============================================================================

export PATH="${HOME}/.local/bin:${HOME}/.opencode/bin:${PATH}"

echo "======================================================================"
echo "🧠 Multi-Agent CLI Status: clemi-pc (AMD Radeon PRO W7800 48 GB)"
echo "======================================================================"

# 1. GPU & Lüfter Status
echo -e "\n[1] AMD Radeon PRO W7800 Hardware, Lüfter & Power-Limit:"
if [ -f "/home/clemi/Projekte/LLM/scripts/gpu-fan-control.sh" ]; then
    /home/clemi/Projekte/LLM/scripts/gpu-fan-control.sh status 2>/dev/null || echo "Fehler beim Abruf der Lüftersteuerung."
else
    echo "gpu-fan-control.sh nicht gefunden."
fi

# 2. Lokale Ports & Dienste
echo -e "\n[2] Lokale Dienste & Ports:"
echo -n "• Ollama (11434):                  "
if curl -s -m 2 http://127.0.0.1:11434/api/tags >/dev/null 2>&1 || systemctl is-active ollama 2>/dev/null | grep -q "active"; then
    echo "✅ ONLINE"
else
    echo "❌ OFFLINE (sudo systemctl start ollama)"
fi

echo -n "• llama-speedup Speculative (5002): "
if curl -s -m 2 http://127.0.0.1:5002/running >/dev/null 2>&1; then
    RUNNING_SPEC=$(curl -s -m 2 http://127.0.0.1:5002/running 2>/dev/null | tr -d '\n' || echo "Bereit")
    echo " ✅ ONLINE (${RUNNING_SPEC:-Kein Modell geladen})"
else
    echo " ⚪ STANDBY (Docker llm-speedup nicht gestartet)"
fi

echo -n "• SearXNG Privatsuche (8081):      "
if ss -lntp 2>/dev/null | grep -q ":8081" || curl -s -m 2 http://127.0.0.1:8081 >/dev/null 2>&1; then
    echo "✅ ONLINE (Docker ai-network)"
else
    echo "❌ OFFLINE"
fi

echo -n "• Open WebUI (3000):               "
if ss -lntp 2>/dev/null | grep -q ":3000" || curl -s -m 2 http://127.0.0.1:3000 >/dev/null 2>&1; then
    echo "✅ ONLINE"
else
    echo "⚪ OFFLINE"
fi

# 3. Geladene Ollama-Modelle
echo -e "\n[3] Aktuell im VRAM geladene Ollama-Modelle:"
TS_IP="$(tailscale ip -4 2>/dev/null || echo '127.0.0.1')"
if command -v ollama &>/dev/null; then
    OLLAMA_OUT=$(OLLAMA_HOST="http://127.0.0.1:11434" timeout 2 ollama ps 2>/dev/null || OLLAMA_HOST="http://${TS_IP}:11434" timeout 2 ollama ps 2>/dev/null || echo "Keine Verbindung oder kein Modell geladen")
    echo "$OLLAMA_OUT"
fi

# 4. Installierte Agent-CLIs
echo -e "\n[4] Installierte Agent-Runtimes & Werkzeuge:"
echo -n "• Aider CLI:    "
command -v aider &>/dev/null && echo "✅ Installiert ($(aider --version 2>/dev/null || echo 'ok')) [Default: qwen3-coder-speed]" || echo "❌ Fehlt"
echo -n "• OpenCode CLI: "
command -v opencode &>/dev/null && echo "✅ Installiert ($(opencode --version 2>/dev/null || echo 'ok'))" || echo "❌ Fehlt"
echo -n "• Goose CLI:    "
command -v goose &>/dev/null && echo "✅ Installiert ($(goose --version 2>/dev/null || echo 'ok'))" || echo "❌ Fehlt"
echo -n "• Node.js/NPX:  "
command -v node &>/dev/null && echo "✅ $(node --version 2>/dev/null || echo 'ok')" || echo "❌ Fehlt"

# 5. Tailscale & Worktrees
echo -e "\n[5] Tailscale & Git Worktrees:"
echo -n "• Tailscale IP: "
if command -v tailscale &>/dev/null; then
    tailscale ip -4 2>/dev/null || echo "Offline/Standby"
else
    echo "Nicht installiert"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_MAIN="${SCRIPT_DIR}/../projects/main"
if [ -d "${PROJECT_MAIN}/.git" ]; then
    echo "• Isolierte Agent-Worktrees (${PROJECT_MAIN}):"
    git -C "${PROJECT_MAIN}" worktree list
fi

echo "======================================================================"
