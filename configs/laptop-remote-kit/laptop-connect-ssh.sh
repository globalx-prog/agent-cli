#!/usr/bin/env bash
set -eo pipefail
# ==============================================================================
# 💻 Laptop 1-Klick-Verbindung zum Multi-Agent-Cockpit auf clemi-pc (via Tailscale)
# ==============================================================================
CLEMI_HOST="${CLEMI_TAILSCALE_IP:-clemi-pc}"
echo "🔗 Verbinde über Tailscale mit Multi-Agent-Studio auf ${CLEMI_HOST}..."
exec ssh -t "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/remote_agent.sh tmux"
